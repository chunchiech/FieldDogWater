package com.andy.fielddogwater.ads

/**
 * Centralized AdMob Identifiers & Constants for FieldDogWater Android.
 *
 * STRICT SAFETY MANDATE:
 * Official Production IDs are strictly restricted to authentic Google Play Release builds.
 * All Debug, Testing, Robolectric, Simulator, CI, and staging environments MUST use Google Official Test IDs.
 * Under no circumstances may official production ad IDs be used during development or test execution.
 */
object AdConstants {
    // Official Android AdMob IDs (Google Play Production Release Only)
    const val PROD_APP_ID = "ca-app-pub-9011851536297498~6506657348"
    const val PROD_REWARDED_UNIT_ID = "ca-app-pub-9011851536297498/9325051515"

    // Google Official Test IDs (Development, Debug, Robolectric, Unit/UI Tests, Emulators)
    const val TEST_APP_ID = "ca-app-pub-3940256099942544~3347511713"
    const val TEST_REWARDED_UNIT_ID = "ca-app-pub-3940256099942544/5224354917"

    // Error Codes
    const val ERROR_CODE_NO_CONSENT = -10
    const val ERROR_CODE_AD_ALREADY_LOADING = -3
    const val ERROR_CODE_NO_ACTIVE_ACTIVITY = -2
    const val ERROR_CODE_AD_NOT_READY = -1
}

/**
 * Operational Ad environment classification.
 */
enum class AdEnvironment(val description: String) {
    TEST_MODE("Google Test Ads (Debug / Robolectric / Emulator / Internal Testing)"),
    PRODUCTION_RELEASE("Official Production AdMob (Google Play Live Release)")
}

/**
 * Diagnostic and UI state machine for Ad lifecycle.
 */
sealed class AdStatus {
    data object Uninitialized : AdStatus()
    data object CheckingConsent : AdStatus()
    data class ConsentRequiredNotGranted(val reason: String) : AdStatus()
    data object InitializingSDK : AdStatus()
    data object Idle : AdStatus()
    data object Loading : AdStatus()
    data object Ready : AdStatus()
    data class FailedToLoad(
        val errorDescription: String,
        val errorCode: Int,
        val errorDomain: String = ""
    ) : AdStatus()
    data object Presenting : AdStatus()
}
