package com.andy.fielddogwater.ads

import android.app.Activity
import kotlinx.coroutines.flow.StateFlow

/**
 * Common interface defining the contract for Google Mobile Ads and UMP privacy operations.
 * Decouples the UI and ViewModels from direct Google Play Services / AdMob SDK dependencies,
 * allowing full unit testability with [FakeAdManager].
 */
interface AdManager {
    val adStatus: StateFlow<AdStatus>
    val isAdLoaded: StateFlow<Boolean>
    val isAdLoading: StateFlow<Boolean>
    val isShowingAd: StateFlow<Boolean>
    val isSdkInitialized: Boolean
    val canRequestAds: Boolean
    val isPrivacyOptionsRequired: Boolean
    val currentEnvironment: AdEnvironment
    val activeAdUnitId: String
    val lastErrorMessage: StateFlow<String?>

    /**
     * Initializes the Mobile Ads SDK and requests UMP consent if necessary.
     */
    fun startSDK(activity: Activity? = null, onConsentCompleted: ((Boolean) -> Unit)? = null)

    /**
     * Requests updated privacy consent from Google UMP.
     */
    fun gatherPrivacyConsent(activity: Activity, onConsentCompleted: ((Boolean) -> Unit)? = null)

    /**
     * Presents the UMP Privacy Options Form to let the user review or modify their consent choices.
     */
    fun presentPrivacyOptionsForm(activity: Activity, onDismissed: ((String?) -> Unit)? = null)

    /**
     * Requests a Rewarded Ad to be loaded or pre-loaded.
     */
    fun loadRewardedAd(onCompleted: ((Boolean, String?) -> Unit)? = null)

    /**
     * Shows the loaded Rewarded Ad on the provided [activity].
     * [onUserEarnedReward] is triggered strictly once upon legitimate reward completion.
     */
    fun showRewardedAd(
        activity: Activity,
        onUserEarnedReward: () -> Unit,
        onDismissed: (() -> Unit)? = null,
        onError: ((String) -> Unit)? = null
    )
}
