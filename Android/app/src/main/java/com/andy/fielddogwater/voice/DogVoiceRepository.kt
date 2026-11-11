package com.andy.fielddogwater.voice

import android.content.Context
import android.content.SharedPreferences
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * Persists and publishes [DogVoiceSettings] using Android SharedPreferences.
 * Fully decoupled from Room Database to strictly protect database schema.
 */
class DogVoiceRepository(
    context: Context,
    prefsName: String = PREFS_NAME
) {
    private val prefs: SharedPreferences =
        context.applicationContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)

    private val _settingsFlow = MutableStateFlow(loadSettings())
    val settingsFlow: StateFlow<DogVoiceSettings> = _settingsFlow.asStateFlow()

    val currentSettings: DogVoiceSettings get() = _settingsFlow.value

    private fun loadSettings(): DogVoiceSettings {
        val enabled = prefs.getBoolean(KEY_VOICE_ENABLED, true)
        val volume = prefs.getFloat(KEY_VOICE_VOLUME, DogVoiceSettings.DEFAULT_VOLUME).coerceIn(0.0f, 1.0f)
        val rate = prefs.getFloat(KEY_VOICE_SPEECH_RATE, DogVoiceSettings.DEFAULT_SPEECH_RATE).coerceIn(0.8f, 1.2f)
        val pitch = prefs.getFloat(KEY_VOICE_PITCH, DogVoiceSettings.DEFAULT_PITCH).coerceIn(0.5f, 2.0f)
        return DogVoiceSettings(
            isEnabled = enabled,
            volume = volume,
            speechRate = rate,
            pitch = pitch
        )
    }

    fun updateEnabled(enabled: Boolean) {
        prefs.edit().putBoolean(KEY_VOICE_ENABLED, enabled).apply()
        _settingsFlow.value = _settingsFlow.value.copy(isEnabled = enabled)
    }

    fun updateVolume(volume: Float) {
        val clamped = volume.coerceIn(0.0f, 1.0f)
        prefs.edit().putFloat(KEY_VOICE_VOLUME, clamped).apply()
        _settingsFlow.value = _settingsFlow.value.copy(volume = clamped)
    }

    fun updateSpeechRate(rate: Float) {
        val clamped = rate.coerceIn(0.8f, 1.2f)
        prefs.edit().putFloat(KEY_VOICE_SPEECH_RATE, clamped).apply()
        _settingsFlow.value = _settingsFlow.value.copy(speechRate = clamped)
    }

    fun updatePitch(pitch: Float) {
        val clamped = pitch.coerceIn(0.5f, 2.0f)
        prefs.edit().putFloat(KEY_VOICE_PITCH, clamped).apply()
        _settingsFlow.value = _settingsFlow.value.copy(pitch = clamped)
    }

    fun resetToDefault() {
        prefs.edit().clear().apply()
        _settingsFlow.value = DogVoiceSettings.DEFAULT
    }

    companion object {
        const val PREFS_NAME = "field_dog_voice_prefs"
        private const val KEY_VOICE_ENABLED = "voice_enabled"
        private const val KEY_VOICE_VOLUME = "voice_volume"
        private const val KEY_VOICE_SPEECH_RATE = "voice_speech_rate"
        private const val KEY_VOICE_PITCH = "voice_pitch"
    }
}
