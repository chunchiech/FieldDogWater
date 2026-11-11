package com.andy.fielddogwater.voice

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.util.Locale

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class DefaultDogVoiceManagerRobolectricTest {

    private lateinit var context: Context
    private lateinit var repository: DogVoiceRepository
    private lateinit var manager: DefaultDogVoiceManager

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
        val prefs = context.getSharedPreferences("test_default_voice_prefs", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
        repository = DogVoiceRepository(context, "test_default_voice_prefs")
        manager = DefaultDogVoiceManager(context, repository)
    }

    @Test
    fun testInitialState_BeforeInit() {
        assertFalse(manager.isSpeaking.value)
        assertNull(manager.currentSpeechText.value)
        assertEquals(DogVoiceStatus.UNINITIALIZED, manager.engineInfo.value.status)
        assertEquals(0.90f, manager.settings.value.volume, 0.001f)
        assertEquals(0.92f, manager.settings.value.speechRate, 0.001f)
        assertEquals(1.18f, manager.settings.value.pitch, 0.001f)
    }

    @Test
    fun testResolveBestVoice_WhenUninitialized_ReturnsSafeFallback() {
        val resolution = manager.resolveBestVoice(isEnglish = false)
        assertNull(resolution.voice)
        assertEquals(VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK, resolution.resolutionTier)
        assertEquals(Locale.TRADITIONAL_CHINESE, resolution.fallbackLocale)
    }

    @Test
    fun testResolveBestVoice_WhenEnglishUninitialized_ReturnsEnglishFallback() {
        val resolution = manager.resolveBestVoice(isEnglish = true)
        assertNull(resolution.voice)
        assertEquals(VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK, resolution.resolutionTier)
        assertEquals(Locale.US, resolution.fallbackLocale)
    }

    @Test
    fun testSpeechThrottling_RapidCallsDoNotCrash() {
        // Calling speak multiple times rapidly should be safely handled and throttled
        manager.speak(DogVoiceEvent.DOG_TAP)
        manager.speak(DogVoiceEvent.DOG_TAP)
        manager.speak(DogVoiceEvent.DOG_TAP)
        // Passes without unhandled exception or audio corruption
    }

    @Test
    fun testShutdown_SafelyResetsState() {
        manager.stop()
        manager.shutdown()
        assertFalse(manager.isSpeaking.value)
        assertNull(manager.currentSpeechText.value)
        assertEquals(DogVoiceStatus.UNINITIALIZED, manager.engineInfo.value.status)
    }
}
