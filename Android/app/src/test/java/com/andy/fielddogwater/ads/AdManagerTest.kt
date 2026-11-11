package com.andy.fielddogwater.ads

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class AdManagerTest {

    private lateinit var context: Context

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
    }

    @Test
    fun testAdIdIntegrity_OfficialAndTestIdsDistinct() {
        // 1. Verify Official Production AdMob IDs
        assertEquals("ca-app-pub-9011851536297498~6506657348", AdConstants.PROD_APP_ID)
        assertEquals("ca-app-pub-9011851536297498/9325051515", AdConstants.PROD_REWARDED_UNIT_ID)

        // 2. Verify Google Official Test IDs
        assertEquals("ca-app-pub-3940256099942544~3347511713", AdConstants.TEST_APP_ID)
        assertEquals("ca-app-pub-3940256099942544/5224354917", AdConstants.TEST_REWARDED_UNIT_ID)

        // 3. Ensure test IDs and production IDs never collide
        assertNotEquals(AdConstants.PROD_APP_ID, AdConstants.TEST_APP_ID)
        assertNotEquals(AdConstants.PROD_REWARDED_UNIT_ID, AdConstants.TEST_REWARDED_UNIT_ID)
    }

    @Test
    fun testRewardedAdManager_EnforcesTestModeInNonProductionBuild() {
        val manager = RewardedAdManager(context)

        // In test runner / debug environment, production environment must be false
        assertFalse("Unit tests must not identify as production environment", manager.isProductionEnvironment)
        assertTrue("Test mode must be enforced in non-production builds", manager.isTestMode)
        assertEquals(AdEnvironment.TEST_MODE, manager.currentEnvironment)
        assertEquals(AdConstants.TEST_REWARDED_UNIT_ID, manager.activeAdUnitId)

        // Attempting to force production mode in non-production must be rejected
        manager.isTestModeOverride = false
        assertTrue("Forcing production mode in test environment must be blocked", manager.isTestMode)
        assertEquals(AdConstants.TEST_REWARDED_UNIT_ID, manager.activeAdUnitId)
    }

    @Test
    fun testAdManager_NoConsentBlocksAdLoading() {
        val fakeManager = FakeAdManager(initialCanRequestAds = false)

        var completedSuccess = true
        var errorMessage: String? = null

        fakeManager.loadRewardedAd { success, error ->
            completedSuccess = success
            errorMessage = error
        }

        assertFalse("Ad load must fail when canRequestAds is false", completedSuccess)
        assertFalse("isAdLoaded must remain false without consent", fakeManager.isAdLoaded.value)
        assertTrue("Status must be ConsentRequiredNotGranted", fakeManager.adStatus.value is AdStatus.ConsentRequiredNotGranted)
        assertNotNull("Error message must be present", errorMessage)
        assertTrue(errorMessage!!.contains("consent", ignoreCase = true))
    }

    @Test
    fun testAdManager_NoConsentBlocksAdShow() {
        val fakeManager = FakeAdManager(initialCanRequestAds = false)
        fakeManager.setAdLoaded(true) // Simulate ad cached before consent revoked

        var rewardGranted = false
        var errorReported: String? = null

        fakeManager.showRewardedAd(
            activity = org.robolectric.Robolectric.buildActivity(android.app.Activity::class.java).get(),
            onUserEarnedReward = { rewardGranted = true },
            onError = { err -> errorReported = err }
        )

        assertFalse("Reward must NOT be granted when canRequestAds is false", rewardGranted)
        assertNotNull("Error callback must be invoked", errorReported)
        assertTrue(errorReported!!.contains("consent", ignoreCase = true))
    }

    @Test
    fun testAdManager_RewardedCallbackSingleExecution() {
        val fakeManager = FakeAdManager(initialCanRequestAds = true)
        fakeManager.setAdLoaded(true)

        var rewardExecutionCount = 0
        var dismissCalled = false

        fakeManager.showRewardedAd(
            activity = org.robolectric.Robolectric.buildActivity(android.app.Activity::class.java).get(),
            onUserEarnedReward = { rewardExecutionCount++ },
            onDismissed = { dismissCalled = true }
        )

        assertEquals("Reward callback must execute strictly once", 1, rewardExecutionCount)
        assertTrue("Dismiss callback must be called", dismissCalled)
        assertFalse("isShowingAd must return to false after dismiss", fakeManager.isShowingAd.value)
        // Verify automatic pre-load for next ad was triggered
        assertEquals("Pre-load of next ad must be triggered automatically", 1, fakeManager.loadAdCalledCount)
    }

    @Test
    fun testAdManager_AdLoadFailureAndRetryFlow() {
        val fakeManager = FakeAdManager(initialCanRequestAds = true)
        fakeManager.simulateLoadFailure = true

        var load1Success = true
        fakeManager.loadRewardedAd { success, _ -> load1Success = success }

        assertFalse("Initial load must fail as simulated", load1Success)
        assertFalse(fakeManager.isAdLoaded.value)
        assertTrue(fakeManager.adStatus.value is AdStatus.FailedToLoad)

        // Retry with recovered condition
        fakeManager.simulateLoadFailure = false
        var load2Success = false
        fakeManager.loadRewardedAd { success, _ -> load2Success = success }

        assertTrue("Retry load must succeed", load2Success)
        assertTrue(fakeManager.isAdLoaded.value)
        assertEquals(AdStatus.Ready, fakeManager.adStatus.value)
    }

    @Test
    fun testAdManager_StartSdkWithConsentAutoInitializes() {
        val fakeManager = FakeAdManager(initialCanRequestAds = true)
        assertFalse(fakeManager.isSdkInitialized)

        var consentCallbackResult = false
        fakeManager.startSDK { canRequest -> consentCallbackResult = canRequest }

        assertTrue("Consent callback must return true", consentCallbackResult)
        assertTrue("SDK must be initialized", fakeManager.isSdkInitialized)
        assertTrue("First rewarded ad must be auto-loaded upon startSDK", fakeManager.isAdLoaded.value)
        assertEquals(AdStatus.Ready, fakeManager.adStatus.value)
    }

    @Test
    fun testAdManager_StartSdkWithoutConsentDoesNotInitialize() {
        val fakeManager = FakeAdManager(initialCanRequestAds = false)

        var consentCallbackResult = true
        fakeManager.startSDK { canRequest -> consentCallbackResult = canRequest }

        assertFalse("Consent callback must return false", consentCallbackResult)
        assertFalse("SDK must NOT initialize without consent", fakeManager.isSdkInitialized)
        assertFalse("Ad must NOT load without consent", fakeManager.isAdLoaded.value)
        assertTrue(fakeManager.adStatus.value is AdStatus.ConsentRequiredNotGranted)
    }

    @Test
    fun testSettingsUiState_ReflectsPrivacyOptionsRequirement() {
        val fakeWithPrivacyOptions = FakeAdManager(
            initialCanRequestAds = true,
            initialIsPrivacyOptionsRequired = true
        )
        assertTrue(fakeWithPrivacyOptions.isPrivacyOptionsRequired)

        val fakeWithoutPrivacyOptions = FakeAdManager(
            initialCanRequestAds = true,
            initialIsPrivacyOptionsRequired = false
        )
        assertFalse(fakeWithoutPrivacyOptions.isPrivacyOptionsRequired)
    }
}
