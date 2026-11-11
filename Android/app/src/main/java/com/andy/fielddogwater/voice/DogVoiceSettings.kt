package com.andy.fielddogwater.voice

/**
 * Status of the local TextToSpeech engine.
 */
enum class DogVoiceStatus {
    UNINITIALIZED,
    INITIALIZING,
    READY,
    LANGUAGE_MISSING_DATA,
    LANGUAGE_NOT_SUPPORTED,
    ERROR
}

/**
 * Snapshot of the active TextToSpeech engine and language readiness.
 */
data class DogVoiceEngineInfo(
    val engineName: String = "",
    val status: DogVoiceStatus = DogVoiceStatus.UNINITIALIZED,
    val currentLanguage: String = "",
    val isLanguageAvailable: Boolean = false,
    val activeVoiceName: String? = null,
    val activeVoiceLocale: String? = null,
    val isOfflineVoice: Boolean = true,
    val errorMessage: String? = null
)

/**
 * User configuration for companion dog voice interactions.
 */
data class DogVoiceSettings(
    val isEnabled: Boolean = true,
    val volume: Float = DEFAULT_VOLUME,
    val speechRate: Float = DEFAULT_SPEECH_RATE,
    val pitch: Float = DEFAULT_PITCH
) {
    init {
        require(volume in 0.0f..1.0f) { "Volume must be in 0.0..1.0 range" }
        require(speechRate in 0.8f..1.2f) { "Speech rate must be in 0.8..1.2 range" }
        require(pitch in 0.5f..2.0f) { "Pitch must be in 0.5..2.0 range" }
    }

    companion object {
        const val DEFAULT_VOLUME: Float = 0.90f
        const val DEFAULT_SPEECH_RATE: Float = 0.92f
        const val DEFAULT_PITCH: Float = 1.18f

        val DEFAULT = DogVoiceSettings(
            isEnabled = true,
            volume = DEFAULT_VOLUME,
            speechRate = DEFAULT_SPEECH_RATE,
            pitch = DEFAULT_PITCH
        )
    }
}
