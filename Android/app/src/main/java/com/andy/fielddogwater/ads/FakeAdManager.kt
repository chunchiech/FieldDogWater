package com.andy.fielddogwater.ads

import android.app.Activity
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * In-memory test fake implementation of [AdManager].
 * Allows rigorous testing of ViewModel, UI, and integration layers without contacting Google Play Services.
 */
class FakeAdManager(
    initialCanRequestAds: Boolean = true,
    initialIsPrivacyOptionsRequired: Boolean = false,
    initialEnvironment: AdEnvironment = AdEnvironment.TEST_MODE
) : AdManager {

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

    override var isSdkInitialized: Boolean = false
        private set

    var canRequestAdsOverride: Boolean = initialCanRequestAds
    override val canRequestAds: Boolean get() = canRequestAdsOverride

    var privacyOptionsRequiredOverride: Boolean = initialIsPrivacyOptionsRequired
    override val isPrivacyOptionsRequired: Boolean get() = privacyOptionsRequiredOverride

    override var currentEnvironment: AdEnvironment = initialEnvironment
    override var activeAdUnitId: String = AdConstants.TEST_REWARDED_UNIT_ID

    var startSdkCalledCount = 0
    var gatherConsentCalledCount = 0
    var loadAdCalledCount = 0
    var showAdCalledCount = 0
    var autoRewardOnShow = true
    var simulateLoadFailure = false

    override fun startSDK(activity: Activity?, onConsentCompleted: ((Boolean) -> Unit)?) {
        startSdkCalledCount++
        if (canRequestAds) {
            isSdkInitialized = true
            _adStatus.value = AdStatus.Idle
            loadRewardedAd()
        } else {
            _adStatus.value = AdStatus.ConsentRequiredNotGranted("Consent not granted")
        }
        onConsentCompleted?.invoke(canRequestAds)
    }

    override fun gatherPrivacyConsent(activity: Activity, onConsentCompleted: ((Boolean) -> Unit)?) {
        gatherConsentCalledCount++
        _adStatus.value = AdStatus.CheckingConsent
        if (canRequestAds) {
            isSdkInitialized = true
            _adStatus.value = if (_isAdLoaded.value) AdStatus.Ready else AdStatus.Idle
        } else {
            _adStatus.value = AdStatus.ConsentRequiredNotGranted("Consent not granted")
        }
        onConsentCompleted?.invoke(canRequestAds)
    }

    override fun presentPrivacyOptionsForm(activity: Activity, onDismissed: ((String?) -> Unit)?) {
        onDismissed?.invoke(null)
    }

    override fun loadRewardedAd(onCompleted: ((Boolean, String?) -> Unit)?) {
        loadAdCalledCount++
        if (!canRequestAds) {
            val err = "Privacy consent required before requesting ads (canRequestAds is false)."
            _adStatus.value = AdStatus.ConsentRequiredNotGranted(err)
            _lastErrorMessage.value = err
            onCompleted?.invoke(false, err)
            return
        }

        if (_isAdLoading.value) {
            onCompleted?.invoke(_isAdLoaded.value, null)
            return
        }

        if (_isAdLoaded.value) {
            onCompleted?.invoke(true, null)
            return
        }

        _isAdLoading.value = true
        _adStatus.value = AdStatus.Loading

        if (simulateLoadFailure) {
            _isAdLoading.value = false
            _isAdLoaded.value = false
            _lastErrorMessage.value = "Simulated ad load failure"
            _adStatus.value = AdStatus.FailedToLoad("Simulated ad load failure", -1)
            onCompleted?.invoke(false, "Simulated ad load failure")
        } else {
            _isAdLoading.value = false
            _isAdLoaded.value = true
            _adStatus.value = AdStatus.Ready
            onCompleted?.invoke(true, null)
        }
    }

    override fun showRewardedAd(
        activity: Activity,
        onUserEarnedReward: () -> Unit,
        onDismissed: (() -> Unit)?,
        onError: ((String) -> Unit)?
    ) {
        showAdCalledCount++
        if (!canRequestAds) {
            val err = "Privacy consent not granted (canRequestAds is false)."
            _lastErrorMessage.value = err
            onError?.invoke(err)
            return
        }

        if (!_isAdLoaded.value) {
            val err = "Rewarded ad is not ready yet."
            _lastErrorMessage.value = err
            onError?.invoke(err)
            loadRewardedAd()
            return
        }

        _isShowingAd.value = true
        _adStatus.value = AdStatus.Presenting

        if (autoRewardOnShow) {
            onUserEarnedReward.invoke()
        }

        _isShowingAd.value = false
        _isAdLoaded.value = false
        _adStatus.value = AdStatus.Idle
        onDismissed?.invoke()

        // Auto preload next ad
        loadRewardedAd()
    }

    fun setAdLoaded(loaded: Boolean) {
        _isAdLoaded.value = loaded
        _adStatus.value = if (loaded) AdStatus.Ready else AdStatus.Idle
    }
}
