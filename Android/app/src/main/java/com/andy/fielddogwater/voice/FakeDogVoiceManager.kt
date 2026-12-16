package com.andy.fielddogwater.voice

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import java.util.Locale

/**
 * Fake implementation of [DogVoiceManager] for robust, deterministic unit and UI testing.
 */
class FakeDogVoiceManager(
    initialSettings: DogVoiceSettings = DogVoiceSettings.DEFAULT
) : DogVoiceManager {

    private val _isSpeaking = MutableStateFlow(false)
    override val isSpeaking: StateFlow<Boolean> = _isSpeaking.asStateFlow()

    private val _currentSpeechText = MutableStateFlow<String?>(null)
    override val currentSpeechText: StateFlow<String?> = _currentSpeechText.asStateFlow()

    private val _engineInfo = MutableStateFlow(
        DogVoiceEngineInfo(
            engineName = "FakeEngine",
            status = DogVoiceStatus.READY,
            currentLanguage = "zh-TW",
            isLanguageAvailable = true,
            activeVoiceName = DogVoiceResolver.VOICE_ZH_TW_PRIMARY,
            activeVoiceLocale = "zh-TW",
            isOfflineVoice = true
        )
    )
    override val engineInfo: StateFlow<DogVoiceEngineInfo> = _engineInfo.asStateFlow()

    private val _settings = MutableStateFlow(initialSettings)
    override val settings: StateFlow<DogVoiceSettings> = _settings.asStateFlow()

    val spokenEvents = mutableListOf<DogVoiceEvent>()
    val spokenTexts = mutableListOf<String>()

    override fun initialize() {
        // no-op for fake
    }

    override fun speak(event: DogVoiceEvent, dogName: String?) {
        if (!settings.value.isEnabled) return
        spokenEvents.add(event)
        val isEnglish = Locale.getDefault().language == "en"
        val text = DogVoiceLines.resolveVoiceLine(null, event, isEnglish = isEnglish)
        spokenTexts.add(text)
        _currentSpeechText.value = text
        _isSpeaking.value = true
    }

    override fun speakText(text: String) {
        if (!settings.value.isEnabled) return
        spokenTexts.add(text)
        _currentSpeechText.value = text
        _isSpeaking.value = true
    }

    override fun speakLine(lineId: String): Boolean {
        if (!settings.value.isEnabled) return false
        val line = DogVoiceCatalog.findLine(lineId) ?: return false
        val isEnglish = Locale.getDefault().language == "en"
        val text = line.localizedSubtitle(isEnglish)
        spokenTexts.add(text)
        _currentSpeechText.value = text
        _isSpeaking.value = true
        return true
    }

    override fun testVoice(dogName: String?) {
        val text = "Test Voice"
        spokenTexts.add(text)
        _currentSpeechText.value = text
        _isSpeaking.value = true
    }

    override fun testVoiceLine(lineId: String): Boolean {
        val line = DogVoiceCatalog.findLine(lineId)
        val isEnglish = Locale.getDefault().language == "en"
        val text = line?.localizedSubtitle(isEnglish) ?: "Test Voice Line: $lineId"
        spokenTexts.add(text)
        _currentSpeechText.value = text
        _isSpeaking.value = true
        return true
    }

    override fun resolveBestVoice(isEnglish: Boolean): VoiceResolutionResult {
        val fallbackLocale = if (isEnglish) Locale.US else Locale.TRADITIONAL_CHINESE
        val voiceName = if (isEnglish) DogVoiceResolver.VOICE_EN_US_PRIMARY else DogVoiceResolver.VOICE_ZH_TW_PRIMARY
        return VoiceResolutionResult(
            voice = null,
            fallbackLocale = fallbackLocale,
            resolutionTier = VoiceResolutionTier.PRIMARY_LOCAL,
            voiceName = voiceName,
            localeTag = fallbackLocale.toLanguageTag(),
            isOffline = true
        )
    }

    override fun stop() {
        _isSpeaking.value = false
        _currentSpeechText.value = null
    }

    override fun shutdown() {
        _isSpeaking.value = false
        _currentSpeechText.value = null
        spokenEvents.clear()
        spokenTexts.clear()
    }

    fun updateSettings(settings: DogVoiceSettings) {
        _settings.value = settings
    }
}
