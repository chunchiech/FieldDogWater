package com.andy.fielddogwater.ads

import android.app.Activity
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.andy.fielddogwater.BuildConfig
import com.google.android.gms.ads.AdError
import com.google.android.gms.ads.AdRequest
import com.google.android.gms.ads.FullScreenContentCallback
import com.google.android.gms.ads.LoadAdError
import com.google.android.gms.ads.MobileAds
import com.google.android.gms.ads.OnUserEarnedRewardListener
import com.google.android.gms.ads.rewarded.RewardedAd
import com.google.android.gms.ads.rewarded.RewardedAdLoadCallback
import com.google.android.ump.ConsentInformation
import com.google.android.ump.ConsentRequestParameters
import com.google.android.ump.UserMessagingPlatform
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Production implementation of [AdManager] for FieldDogWater Android.
 *
 * Implements Google Mobile Ads SDK Rewarded Video & Google User Messaging Platform (UMP).
 * Features:
 * - Environment Isolation: Strictly enforces Google Test IDs in Debug, Test, and non-release builds.
 * - UMP Privacy Compliance: Respects canRequestAds, supports GDPR Privacy Options form.
 * - Cache Management: Automatically pre-loads the next ad upon ad dismissal or SDK start.
 * - Reentrancy & Duplicate Protection: Prevents duplicate ad requests and ensures [OnUserEarnedRewardListener]
 *   grants reward strictly once per ad impression.
 */
class RewardedAdManager(
    context: Context
) : AdManager {

    companion object {
        private const val TAG = "RewardedAdManager"

        @Volatile
        private var instance: RewardedAdManager? = null

        fun getInstance(context: Context): RewardedAdManager {
            return instance ?: synchronized(this) {
                instance ?: RewardedAdManager(context.applicationContext).also { instance = it }
            }
        }
    }

    private val appContext: Context = context.applicationContext
    private val mainHandler = Handler(Looper.getMainLooper())

    // MARK: - Ad Environment & Isolation

    /**
     * Determines whether the runtime is an authentic Production Release.
     * Guaranteed false in all Debug builds, unit tests, and staging configurations.
     */
    val isProductionEnvironment: Boolean
        get() = !BuildConfig.DEBUG && BuildConfig.IS_PRODUCTION_ADS

    /**
     * Optional manual override to force test mode in production for QA testing.
     * Note: Overriding to production in non-production is STRICTLY FORBIDDEN and ignored.
     */
    var isTestModeOverride: Boolean? = null
        set(value) {
            if (!isProductionEnvironment && value == false) {
                Log.w(TAG, "[AdMob Warning] Disallowed forcing production mode in non-production build. Test mode remains active.")
                field = null
                return
            }
            field = value
        }

    val isTestMode: Boolean
        get() {
            // 1. Fail-safe: Always enforce test mode in non-production builds
            if (!isProductionEnvironment) return true
            // 2. In authentic production, allow QA override to test mode
            if (isTestModeOverride == true) return true
            return false
        }

    override val currentEnvironment: AdEnvironment
        get() = if (isTestMode) AdEnvironment.TEST_MODE else AdEnvironment.PRODUCTION_RELEASE

    override val activeAdUnitId: String
        get() = if (isTestMode) AdConstants.TEST_REWARDED_UNIT_ID else AdConstants.PROD_REWARDED_UNIT_ID

    // MARK: - Published Reactive State

    private val _adStatus = MutableStateFlow<AdStatus>(AdStatus.Uninitialized)
    override val adStatus: StateFlow<AdStatus> = _adStatus.asStateFlow()

    private val _isAdLoaded = MutableStateFlow(false)
    override val isAdLoaded: StateFlow<Boolean> = _isAdLoaded.asStateFlow()

    private val _isAdLoading = MutableStateFlow(false)
    override val isAdLoading: StateFlow<Boolean> = _isAdLoading.asStateFlow()

    private val _isShowingAd = MutableStateFlow(false)
    override val isShowingAd: StateFlow<Boolean> = _isShowingAd.asStateFlow()

    private val _lastErrorMessage = MutableStateFlow<String?>(null)
    override val lastErrorMessage: StateFlow<String?> = _lastErrorMessage.asStateFlow()

    @Volatile
    private var _isSdkInitialized: Boolean = false
    override val isSdkInitialized: Boolean get() = _isSdkInitialized

    private val isInitializingSdk = AtomicBoolean(false)
    private var rewardedAd: RewardedAd? = null
    private var rewardEarnedInCurrentSession: Boolean = false

    // UMP Consent
    private val consentInformation: ConsentInformation by lazy {
        UserMessagingPlatform.getConsentInformation(appContext)
    }

    override val canRequestAds: Boolean
        get() = consentInformation.canRequestAds()

    override val isPrivacyOptionsRequired: Boolean
        get() = consentInformation.privacyOptionsRequirementStatus ==
                ConsentInformation.PrivacyOptionsRequirementStatus.REQUIRED

    // MARK: - SDK Initialization & UMP Consent

    override fun startSDK(activity: Activity?, onConsentCompleted: ((Boolean) -> Unit)?) {
        Log.d(TAG, "[AdMob] Starting SDK flow. Environment: ${currentEnvironment.name}, canRequestAds: $canRequestAds")

        // 1. Fast path: If consent is already available from previous session, initialize SDK immediately
        if (canRequestAds) {
            initializeMobileAdsSDK()
        }

        // 2. If activity is provided, request updated consent information
        if (activity != null) {
            gatherPrivacyConsent(activity) { canRequest ->
                if (canRequest) {
                    initializeMobileAdsSDK()
                } else {
                    Log.w(TAG, "[AdMob UMP] Consent pending or not granted. Ads will not be requested.")
                }
                onConsentCompleted?.invoke(canRequest)
            }
        } else {
            onConsentCompleted?.invoke(canRequestAds)
        }
    }

    override fun gatherPrivacyConsent(activity: Activity, onConsentCompleted: ((Boolean) -> Unit)?) {
        val params = ConsentRequestParameters.Builder()
            .setTagForUnderAgeOfConsent(false)
            .build()

        _adStatus.value = AdStatus.CheckingConsent
        Log.d(TAG, "[AdMob UMP] Requesting consent info update...")

        consentInformation.requestConsentInfoUpdate(
            activity,
            params,
            {
                UserMessagingPlatform.loadAndShowConsentFormIfRequired(activity) { formError ->
                    val canRequest = consentInformation.canRequestAds()
                    if (formError != null) {
                        Log.e(TAG, "[AdMob UMP Error] Consent form error: [${formError.errorCode}] ${formError.message}")
                        _lastErrorMessage.value = formError.message
                    }
                    Log.d(TAG, "[AdMob UMP] Consent flow finished. canRequestAds: $canRequest")
                    if (canRequest) {
                        _adStatus.value = if (_isAdLoaded.value) AdStatus.Ready else AdStatus.Idle
                        initializeMobileAdsSDK()
                    } else {
                        _adStatus.value = AdStatus.ConsentRequiredNotGranted(formError?.message ?: "Consent not granted")
                    }
                    onConsentCompleted?.invoke(canRequest)
                }
            },
            { requestError ->
                Log.e(TAG, "[AdMob UMP Error] Consent update failed: [${requestError.errorCode}] ${requestError.message}")
                _lastErrorMessage.value = requestError.message
                // Fallback to cached UMP state (do NOT assume false or force true)
                val canRequest = consentInformation.canRequestAds()
                Log.d(TAG, "[AdMob UMP] Fallback to cached canRequestAds: $canRequest")
                if (canRequest) {
                    _adStatus.value = if (_isAdLoaded.value) AdStatus.Ready else AdStatus.Idle
                    initializeMobileAdsSDK()
                } else {
                    _adStatus.value = AdStatus.ConsentRequiredNotGranted(requestError.message)
                }
                onConsentCompleted?.invoke(canRequest)
            }
        )
    }

    override fun presentPrivacyOptionsForm(activity: Activity, onDismissed: ((String?) -> Unit)?) {
        Log.d(TAG, "[AdMob UMP] Presenting privacy options form...")
        UserMessagingPlatform.showPrivacyOptionsForm(activity) { formError ->
            if (formError != null) {
                Log.e(TAG, "[AdMob UMP Error] Privacy options error: [${formError.errorCode}] ${formError.message}")
                _lastErrorMessage.value = formError.message
            }
            val canRequest = consentInformation.canRequestAds()
            if (canRequest && !_isSdkInitialized) {
                initializeMobileAdsSDK()
            }
            onDismissed?.invoke(formError?.message)
        }
    }

    private fun initializeMobileAdsSDK(onCompleted: (() -> Unit)? = null) {
        if (!canRequestAds) {
            Log.w(TAG, "[AdMob] Cannot initialize Mobile Ads SDK: canRequestAds is false.")
            _adStatus.value = AdStatus.ConsentRequiredNotGranted("canRequestAds is false")
            return
        }

        if (_isSdkInitialized) {
            // Already initialized; if no ad is cached or loading, trigger preload
            if (rewardedAd == null && !_isAdLoading.value) {
                loadRewardedAd()
            }
            onCompleted?.invoke()
            return
        }

        if (isInitializingSdk.compareAndSet(false, true)) {
            _adStatus.value = AdStatus.InitializingSDK
            Log.d(TAG, "[AdMob] Initializing MobileAds in ${currentEnvironment.name} with App ID: ${if (isTestMode) AdConstants.TEST_APP_ID else AdConstants.PROD_APP_ID}...")

            MobileAds.initialize(appContext) { initStatus ->
                _isSdkInitialized = true
                isInitializingSdk.set(false)
                _adStatus.value = AdStatus.Idle
                Log.d(TAG, "[AdMob] MobileAds initialized successfully. Preloading rewarded ad...")
                loadRewardedAd()
                onCompleted?.invoke()
            }
        }
    }

    // MARK: - Rewarded Ad Loading & Caching

    override fun loadRewardedAd(onCompleted: ((Boolean, String?) -> Unit)?) {
        // 1. Consent check
        if (!canRequestAds) {
            val errorMsg = "Privacy consent required before requesting ads (canRequestAds is false)."
            Log.w(TAG, "[AdMob] $errorMsg")
            _adStatus.value = AdStatus.ConsentRequiredNotGranted(errorMsg)
            _lastErrorMessage.value = errorMsg
            onCompleted?.invoke(false, errorMsg)
            return
        }

        // 2. Avoid duplicate concurrent load requests
        if (_isAdLoading.value) {
            Log.d(TAG, "[AdMob] Rewarded ad is already loading, skipping duplicate request.")
            onCompleted?.invoke(_isAdLoaded.value, null)
            return
        }

        // 3. Reuse cached ad if still valid and not currently showing
        if (rewardedAd != null && _isAdLoaded.value) {
            Log.d(TAG, "[AdMob] Rewarded ad already loaded and cached, ready to show.")
            onCompleted?.invoke(true, null)
            return
        }

        val unitId = activeAdUnitId
        _isAdLoading.value = true
        _adStatus.value = AdStatus.Loading
        _lastErrorMessage.value = null

        Log.d(TAG, "[AdMob] Loading rewarded ad with Unit ID: $unitId (isTestMode: $isTestMode)...")

        val adRequest = AdRequest.Builder().build()
        RewardedAd.load(
            appContext,
            unitId,
            adRequest,
            object : RewardedAdLoadCallback() {
                override fun onAdLoaded(ad: RewardedAd) {
                    mainHandler.post {
                        Log.d(TAG, "[AdMob] Rewarded ad loaded successfully and ready.")
                        rewardedAd = ad
                        _isAdLoaded.value = true
                        _isAdLoading.value = false
                        _adStatus.value = AdStatus.Ready
                        _lastErrorMessage.value = null
                        onCompleted?.invoke(true, null)
                    }
                }

                override fun onAdFailedToLoad(loadAdError: LoadAdError) {
                    mainHandler.post {
                        val desc = loadAdError.message
                        val code = loadAdError.code
                        val domain = loadAdError.domain
                        Log.e(TAG, "[AdMob Error] Failed to load rewarded ad: [$domain Code $code] $desc")
                        rewardedAd = null
                        _isAdLoaded.value = false
                        _isAdLoading.value = false
                        _lastErrorMessage.value = desc
                        _adStatus.value = AdStatus.FailedToLoad(
                            errorDescription = desc,
                            errorCode = code,
                            errorDomain = domain
                        )
                        onCompleted?.invoke(false, desc)
                    }
                }
            }
        )
    }

    // MARK: - Rewarded Ad Presentation

    override fun showRewardedAd(
        activity: Activity,
        onUserEarnedReward: () -> Unit,
        onDismissed: (() -> Unit)?,
        onError: ((String) -> Unit)?
    ) {
        // 1. Consent Check
        if (!canRequestAds) {
            val msg = "Privacy consent not granted (canRequestAds is false)."
            Log.e(TAG, "[AdMob Error] showRewardedAd blocked: $msg")
            _lastErrorMessage.value = msg
            onError?.invoke(msg)
            return
        }

        // 2. Loading Check
        if (_isAdLoading.value) {
            val msg = "Ad is currently loading. Please wait."
            Log.w(TAG, "[AdMob Error] showRewardedAd blocked: $msg")
            _lastErrorMessage.value = msg
            onError?.invoke(msg)
            return
        }

        // 3. Ad Availability Check
        val ad = rewardedAd
        if (ad == null || !_isAdLoaded.value) {
            val msg = "Rewarded ad is not ready yet."
            Log.e(TAG, "[AdMob Error] showRewardedAd failed: ad is null.")
            _lastErrorMessage.value = msg
            onError?.invoke(msg)
            // Trigger pre-load automatically for next attempt
            loadRewardedAd()
            return
        }

        // 4. Setup single-use reward listener & full screen content callback
        rewardEarnedInCurrentSession = false
        _isShowingAd.value = true
        _adStatus.value = AdStatus.Presenting

        ad.fullScreenContentCallback = object : FullScreenContentCallback() {
            override fun onAdShowedFullScreenContent() {
                Log.d(TAG, "[AdMob] Rewarded ad showed full screen content.")
                _isShowingAd.value = true
                _adStatus.value = AdStatus.Presenting
            }

            override fun onAdDismissedFullScreenContent() {
                Log.d(TAG, "[AdMob] Rewarded ad dismissed. Automatically pre-loading next ad...")
                _isShowingAd.value = false
                rewardedAd = null
                _isAdLoaded.value = false
                _adStatus.value = AdStatus.Idle
                onDismissed?.invoke()
                // Auto pre-load next rewarded ad so user is never stalled
                loadRewardedAd()
            }

            override fun onAdFailedToShowFullScreenContent(adError: AdError) {
                Log.e(TAG, "[AdMob Error] Ad failed to show: [${adError.code}] ${adError.message}")
                _isShowingAd.value = false
                rewardedAd = null
                _isAdLoaded.value = false
                _lastErrorMessage.value = adError.message
                _adStatus.value = AdStatus.FailedToLoad(
                    errorDescription = adError.message,
                    errorCode = adError.code,
                    errorDomain = adError.domain
                )
                onError?.invoke(adError.message)
                // Preload next ad
                loadRewardedAd()
            }

            override fun onAdImpression() {
                Log.d(TAG, "[AdMob] Rewarded ad recorded impression.")
            }

            override fun onAdClicked() {
                Log.d(TAG, "[AdMob] Rewarded ad recorded click.")
            }
        }

        Log.d(TAG, "[AdMob] Presenting rewarded ad (Environment: ${currentEnvironment.name}, UnitID: $activeAdUnitId)...")
        ad.show(
            activity,
            OnUserEarnedRewardListener { rewardItem ->
                if (rewardEarnedInCurrentSession) {
                    Log.w(TAG, "[AdMob Warning] Duplicate reward callback prevented.")
                    return@OnUserEarnedRewardListener
                }
                rewardEarnedInCurrentSession = true
                Log.d(TAG, "[AdMob] Valid user reward earned! Type: ${rewardItem.type}, Amount: ${rewardItem.amount}. Executing callback.")
                mainHandler.post {
                    onUserEarnedReward.invoke()
                }
            }
        )
    }
}
