package com.andy.fielddogwater.voice

import android.content.Context
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import android.util.Log
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import java.util.Locale
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Interface defining contract for companion dog voice interactions.
 */
interface DogVoiceManager {
    val isSpeaking: StateFlow<Boolean>
    val currentSpeechText: StateFlow<String?>
    val engineInfo: StateFlow<DogVoiceEngineInfo>
    val settings: StateFlow<DogVoiceSettings>

    fun initialize()
    fun speak(event: DogVoiceEvent, dogName: String? = null)
    fun speakText(text: String)
    fun speakLine(lineId: String): Boolean = false
    fun testVoice(dogName: String? = null)
    fun testVoiceLine(lineId: String): Boolean = false
    fun resolveBestVoice(isEnglish: Boolean = Locale.getDefault().language == "en"): VoiceResolutionResult
    fun stop()
    fun shutdown()
}

/**
 * Production implementation of [DogVoiceManager] utilizing pluggable audio assets
 * with automatic fallback to native Android [TextToSpeech].
 */
class DefaultDogVoiceManager(
    private val context: Context,
    private val repository: DogVoiceRepository,
    private val coroutineScope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
    val assetResolver: VoiceAssetResolver = VoiceAssetResolver(context),
    val audioPlayer: DogVoiceAudioPlayer = DogVoiceAudioPlayer(context)
) : DogVoiceManager {

    companion object {
        private const val TAG = "DogVoiceManager"
        private const val THROTTLE_MS = 250L

        @Volatile
        private var instance: DefaultDogVoiceManager? = null

        fun getInstance(
            context: Context,
            repository: DogVoiceRepository,
            assetResolver: VoiceAssetResolver = VoiceAssetResolver(context.applicationContext),
            audioPlayer: DogVoiceAudioPlayer = DogVoiceAudioPlayer(context.applicationContext)
        ): DefaultDogVoiceManager {
            return instance ?: synchronized(this) {
                instance ?: DefaultDogVoiceManager(
                    context = context.applicationContext,
                    repository = repository,
                    coroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate),
                    assetResolver = assetResolver,
                    audioPlayer = audioPlayer
                ).also { instance = it }
            }
        }
    }

    private val appContext: Context = context.applicationContext
    private val mainHandler = Handler(Looper.getMainLooper())

    private val _isSpeaking = MutableStateFlow(false)
    override val isSpeaking: StateFlow<Boolean> = _isSpeaking.asStateFlow()

    private val _currentSpeechText = MutableStateFlow<String?>(null)
    override val currentSpeechText: StateFlow<String?> = _currentSpeechText.asStateFlow()

    private val _engineInfo = MutableStateFlow(DogVoiceEngineInfo())
    override val engineInfo: StateFlow<DogVoiceEngineInfo> = _engineInfo.asStateFlow()

    override val settings: StateFlow<DogVoiceSettings> = repository.settingsFlow

    @Volatile
    private var tts: TextToSpeech? = null

    @Volatile
    private var isTtsInitialized: Boolean = false

    private val isInitializing = AtomicBoolean(false)
    private var lastSpeechTimestamp: Long = 0L

    init {
        // Observe settings changes and apply immediately to TTS
        coroutineScope.launch {
            repository.settingsFlow.collect { newSettings ->
                applySpeechParameters(newSettings)
            }
        }
    }

    override fun initialize() {
        if (isTtsInitialized && tts != null) {
            return
        }

        if (isInitializing.compareAndSet(false, true)) {
            _engineInfo.value = _engineInfo.value.copy(status = DogVoiceStatus.INITIALIZING)
            Log.d(TAG, "Initializing Android TextToSpeech...")

            try {
                tts = TextToSpeech(appContext) { status ->
                    mainHandler.post {
                        isInitializing.set(false)
                        if (status == TextToSpeech.SUCCESS) {
                            isTtsInitialized = true
                            setupUtteranceListener()
                            applyLocaleAndReadiness()
                            applySpeechParameters(repository.currentSettings)
                            Log.d(TAG, "TextToSpeech initialized successfully: defaultEngine=${tts?.defaultEngine}")
                        } else {
                            isTtsInitialized = false
                            _engineInfo.value = DogVoiceEngineInfo(
                                engineName = tts?.defaultEngine ?: "Unknown",
                                status = DogVoiceStatus.ERROR,
                                currentLanguage = Locale.getDefault().toLanguageTag(),
                                isLanguageAvailable = false,
                                errorMessage = "TextToSpeech init failed with status: $status"
                            )
                            Log.e(TAG, "TextToSpeech initialization failed: status=$status")
                        }
                    }
                }
            } catch (e: Exception) {
                isInitializing.set(false)
                isTtsInitialized = false
                _engineInfo.value = DogVoiceEngineInfo(
                    engineName = "Unavailable",
                    status = DogVoiceStatus.ERROR,
                    currentLanguage = Locale.getDefault().toLanguageTag(),
                    isLanguageAvailable = false,
                    errorMessage = e.message
                )
                Log.e(TAG, "Exception initializing TextToSpeech", e)
            }
        }
    }

    private fun setupUtteranceListener() {
        tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {
                Log.i(TAG, "Utterance onStart: id=$utteranceId")
                mainHandler.post {
                    _isSpeaking.value = true
                }
            }

            override fun onDone(utteranceId: String?) {
                Log.i(TAG, "Utterance onDone: id=$utteranceId")
                mainHandler.post {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                }
            }

            override fun onError(utteranceId: String?) {
                Log.e(TAG, "Utterance onError: id=$utteranceId")
                mainHandler.post {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                }
            }

            override fun onError(utteranceId: String?, errorCode: Int) {
                Log.e(TAG, "Utterance onError: id=$utteranceId, errorCode=$errorCode")
                mainHandler.post {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                }
            }
        })
    }

    override fun resolveBestVoice(isEnglish: Boolean): VoiceResolutionResult {
        val ttsInstance = tts
        if (!isTtsInitialized || ttsInstance == null) {
            val fallbackLocale = if (isEnglish) Locale.US else Locale.TRADITIONAL_CHINESE
            return VoiceResolutionResult(
                voice = null,
                fallbackLocale = fallbackLocale,
                resolutionTier = VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK,
                voiceName = "TTS Uninitialized",
                localeTag = fallbackLocale.displayName,
                isOffline = true
            )
        }
        return DogVoiceResolver.resolveBestVoice(ttsInstance, isEnglish)
    }

    private fun applyLocaleAndReadiness() {
        val ttsInstance = tts ?: return
        val isEnglish = Locale.getDefault().language == "en"

        val resolution = resolveBestVoice(isEnglish)
        var isVoiceSetSuccessfully = false

        if (resolution.voice != null) {
            try {
                val setResult = ttsInstance.setVoice(resolution.voice)
                if (setResult == TextToSpeech.SUCCESS) {
                    isVoiceSetSuccessfully = true
                    Log.i(TAG, "Voice selected: ${resolution.voice.name} (${resolution.localeTag}, Tier: ${resolution.resolutionTier})")
                } else {
                    Log.w(TAG, "setVoice returned non-success code $setResult for ${resolution.voice.name}")
                }
            } catch (e: Exception) {
                Log.w(TAG, "Failed to set voice ${resolution.voice.name}", e)
            }
        }

        var chosenLocale = resolution.fallbackLocale
        if (!isVoiceSetSuccessfully) {
            val targetLocale = if (isEnglish) Locale.US else Locale.TRADITIONAL_CHINESE
            val fallbackLocale = if (isEnglish) Locale.ENGLISH else Locale.CHINESE

            chosenLocale = targetLocale
            var langResult = ttsInstance.isLanguageAvailable(targetLocale)

            if (langResult < TextToSpeech.LANG_AVAILABLE) {
                val fallbackResult = ttsInstance.isLanguageAvailable(fallbackLocale)
                if (fallbackResult >= TextToSpeech.LANG_AVAILABLE) {
                    chosenLocale = fallbackLocale
                    langResult = fallbackResult
                }
            }

            try {
                ttsInstance.language = chosenLocale
                Log.i(TAG, "Fallback to system locale: ${chosenLocale.displayName}")
            } catch (e: Exception) {
                Log.w(TAG, "Failed to set fallback language on TTS", e)
            }
        }

        val (status, isAvailable) = when (ttsInstance.isLanguageAvailable(chosenLocale)) {
            TextToSpeech.LANG_AVAILABLE,
            TextToSpeech.LANG_COUNTRY_AVAILABLE,
            TextToSpeech.LANG_COUNTRY_VAR_AVAILABLE -> Pair(DogVoiceStatus.READY, true)
            TextToSpeech.LANG_MISSING_DATA -> Pair(DogVoiceStatus.LANGUAGE_MISSING_DATA, false)
            else -> Pair(DogVoiceStatus.LANGUAGE_NOT_SUPPORTED, false)
        }

        _engineInfo.value = DogVoiceEngineInfo(
            engineName = ttsInstance.defaultEngine ?: "Android TTS",
            status = status,
            currentLanguage = chosenLocale.displayName,
            isLanguageAvailable = isAvailable,
            activeVoiceName = if (isVoiceSetSuccessfully) resolution.voice?.name else resolution.voiceName,
            activeVoiceLocale = resolution.localeTag,
            isOfflineVoice = resolution.isOffline,
            errorMessage = if (!isAvailable) "TTS isLanguageAvailable returned false for $chosenLocale" else null
        )
    }

    private fun applySpeechParameters(settings: DogVoiceSettings) {
        val ttsInstance = tts ?: return
        if (!isTtsInitialized) return

        try {
            ttsInstance.setSpeechRate(settings.speechRate)
            ttsInstance.setPitch(settings.pitch)
        } catch (e: Exception) {
            Log.w(TAG, "Failed to apply speech parameters", e)
        }
    }

    override fun speak(event: DogVoiceEvent, dogName: String?) {
        if (!settings.value.isEnabled) {
            Log.d(TAG, "Speech skipped: voice is disabled in settings")
            return
        }

        val now = System.currentTimeMillis()
        if (now - lastSpeechTimestamp < THROTTLE_MS) {
            Log.d(TAG, "Speech throttled to prevent spam")
            return
        }
        lastSpeechTimestamp = now

        // Enforce audio cleanliness: stop prior audio player and TTS playback immediately
        stopPlayback()

        val isEnglish = Locale.getDefault().language == "en"
        val catalogLine = DogVoiceCatalog.randomLineForEvent(event)
        val text = catalogLine?.localizedSubtitle(isEnglish)
            ?: DogVoiceLines.resolveVoiceLine(appContext, event, isEnglish)

        // Priority 1: Check language-isolated audio asset
        if (catalogLine != null && assetResolver.hasAsset(catalogLine.id, isEnglish)) {
            val played = audioPlayer.play(
                lineId = catalogLine.id,
                resolver = assetResolver,
                isEnglish = isEnglish,
                volume = settings.value.volume,
                speechRate = settings.value.speechRate,
                onStart = {
                    _isSpeaking.value = true
                    _currentSpeechText.value = text
                },
                onCompletion = {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                },
                onError = {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                }
            )
            if (played) {
                Log.i(TAG, "[Audio Asset] Playing pluggable audio asset (isEnglish=$isEnglish): ${catalogLine.id} ($text)")
                return
            }
            Log.w(TAG, "[Audio Asset Failed] Fallback to TTS for line ${catalogLine.id} (isEnglish=$isEnglish)")
        }

        // Priority 2: Fallback to Android native TextToSpeech
        Log.i(TAG, "[TTS Fallback] Event: $event (isEnglish=$isEnglish) -> '$text'")
        speakTextInternal(text, isEnglish = isEnglish, bypassThrottle = true)
    }

    override fun speakLine(lineId: String): Boolean {
        if (!settings.value.isEnabled) return false
        val catalogLine = DogVoiceCatalog.findLine(lineId) ?: return false

        val now = System.currentTimeMillis()
        if (now - lastSpeechTimestamp < THROTTLE_MS) {
            return false
        }
        lastSpeechTimestamp = now

        stopPlayback()

        val isEnglish = Locale.getDefault().language == "en"
        val subtitle = catalogLine.localizedSubtitle(isEnglish)

        if (assetResolver.hasAsset(lineId, isEnglish)) {
            val played = audioPlayer.play(
                lineId = lineId,
                resolver = assetResolver,
                isEnglish = isEnglish,
                volume = settings.value.volume,
                speechRate = settings.value.speechRate,
                onStart = {
                    _isSpeaking.value = true
                    _currentSpeechText.value = subtitle
                },
                onCompletion = {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                },
                onError = {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                }
            )
            if (played) return true
        }

        speakTextInternal(subtitle, isEnglish = isEnglish, bypassThrottle = true)
        return true
    }

    override fun speakText(text: String) {
        if (!settings.value.isEnabled) {
            return
        }
        audioPlayer.stop()
        speakTextInternal(text)
    }

    override fun testVoice(dogName: String?) {
        testVoiceLine(DogVoiceCatalog.greeting01.id)
    }

    override fun testVoiceLine(lineId: String): Boolean {
        val catalogLine = DogVoiceCatalog.findLine(lineId)
        val isEnglish = Locale.getDefault().language == "en"
        val subtitle = catalogLine?.localizedSubtitle(isEnglish)
            ?: DogVoiceLines.resolveVoiceLine(appContext, DogVoiceEvent.DOG_TAP, isEnglish)

        stopPlayback()

        // Priority 1: Pluggable Audio Asset strictly matching target language
        if (assetResolver.hasAsset(lineId, isEnglish)) {
            val played = audioPlayer.play(
                lineId = lineId,
                resolver = assetResolver,
                isEnglish = isEnglish,
                volume = settings.value.volume,
                speechRate = settings.value.speechRate,
                onStart = {
                    _isSpeaking.value = true
                    _currentSpeechText.value = subtitle
                },
                onCompletion = {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                },
                onError = {
                    _isSpeaking.value = false
                    _currentSpeechText.value = null
                }
            )
            if (played) {
                Log.i(TAG, "[Test Voice - Audio Asset] Line: $lineId (isEnglish=$isEnglish) -> '$subtitle'")
                return true
            }
        }

        // Priority 2: Fallback to Android native TextToSpeech matching language
        Log.i(TAG, "[Test Voice - TTS Fallback] Line: $lineId (isEnglish=$isEnglish) -> '$subtitle'")
        speakTextInternal(subtitle, isEnglish = isEnglish, bypassEnabledCheck = true, bypassThrottle = true)
        return true
    }

    private fun speakTextInternal(
        text: String,
        isEnglish: Boolean = Locale.getDefault().language == "en",
        bypassEnabledCheck: Boolean = false,
        bypassThrottle: Boolean = false
    ) {
        if (text.isBlank()) return
        if (!bypassEnabledCheck && !settings.value.isEnabled) return

        if (!bypassThrottle) {
            val now = System.currentTimeMillis()
            if (now - lastSpeechTimestamp < THROTTLE_MS) {
                Log.d(TAG, "Speech throttled to prevent spam")
                return
            }
            lastSpeechTimestamp = now
        }

        if (!isTtsInitialized || tts == null) {
            initialize()
            // Fail-safe: if not yet ready, ignore rather than blocking or crashing
            Log.w(TAG, "TTS not yet initialized, speech queued/skipped safely.")
            return
        }

        try {
            val ttsInstance = tts ?: return

            // Ensure current active voice matches target language
            val resolution = resolveBestVoice(isEnglish)
            if (resolution.voice != null) {
                try {
                    ttsInstance.setVoice(resolution.voice)
                } catch (e: Exception) {
                    ttsInstance.language = resolution.fallbackLocale
                }
            } else {
                ttsInstance.language = resolution.fallbackLocale
            }

            // Re-apply latest rate and pitch (0.92f rate, 1.18f pitch by default)
            ttsInstance.setSpeechRate(settings.value.speechRate)
            ttsInstance.setPitch(settings.value.pitch)

            val params = Bundle().apply {
                putFloat(TextToSpeech.Engine.KEY_PARAM_VOLUME, settings.value.volume)
            }
            val utteranceId = "dog_voice_${System.currentTimeMillis()}"

            _currentSpeechText.value = text
            val result = ttsInstance.speak(
                text,
                TextToSpeech.QUEUE_FLUSH,
                params,
                utteranceId
            )
            Log.i(TAG, "Speaking voice text (isEnglish=$isEnglish): '$text', result code: $result, voice: ${resolution.voiceName}, pitch: ${settings.value.pitch}, rate: ${settings.value.speechRate}")
            if (result != TextToSpeech.SUCCESS) {
                Log.w(TAG, "TextToSpeech.speak returned non-success code: $result")
                _isSpeaking.value = false
                _currentSpeechText.value = null
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error executing TextToSpeech.speak", e)
            _isSpeaking.value = false
            _currentSpeechText.value = null
        }
    }

    private fun stopPlayback() {
        try {
            audioPlayer.stop()
        } catch (e: Exception) {
            Log.w(TAG, "Error stopping audio player", e)
        }
        try {
            tts?.stop()
        } catch (e: Exception) {
            Log.w(TAG, "Error stopping TTS", e)
        }
    }

    override fun stop() {
        stopPlayback()
        _isSpeaking.value = false
        _currentSpeechText.value = null
    }

    override fun shutdown() {
        try {
            Log.i(TAG, "shutdown() invoked: releasing audio player and TTS engine resources")
            audioPlayer.release()
            tts?.stop()
            tts?.shutdown()
        } catch (e: Exception) {
            Log.w(TAG, "Error shutting down voice playback", e)
        }
        tts = null
        isTtsInitialized = false
        _isSpeaking.value = false
        _currentSpeechText.value = null
        _engineInfo.value = DogVoiceEngineInfo()
    }
}
