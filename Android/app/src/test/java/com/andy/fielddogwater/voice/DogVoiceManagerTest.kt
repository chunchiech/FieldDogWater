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

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class DogVoiceManagerTest {

    private lateinit var fakeManager: FakeDogVoiceManager
    private lateinit var repository: DogVoiceRepository
    private lateinit var context: Context

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
        val prefs = context.getSharedPreferences("test_manager_prefs", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
        repository = DogVoiceRepository(context, "test_manager_prefs")
        fakeManager = FakeDogVoiceManager(repository.currentSettings)
    }

    @Test
    fun testInitialState() {
        assertFalse(fakeManager.isSpeaking.value)
        assertNull(fakeManager.currentSpeechText.value)
        assertEquals(DogVoiceStatus.READY, fakeManager.engineInfo.value.status)
        assertTrue(fakeManager.settings.value.isEnabled)
        assertEquals(0.90f, fakeManager.settings.value.volume, 0.001f)
        assertEquals(0.92f, fakeManager.settings.value.speechRate, 0.001f)
        assertEquals(1.18f, fakeManager.settings.value.pitch, 0.001f)
    }

    @Test
    fun testSpeakEvent_WhenEnabled_RecordsEventAndText() {
        fakeManager.speak(DogVoiceEvent.DOG_TAP)

        assertEquals(1, fakeManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.DOG_TAP, fakeManager.spokenEvents[0])
        assertEquals(1, fakeManager.spokenTexts.size)
        assertTrue(fakeManager.isSpeaking.value)
        assertNotNull(fakeManager.currentSpeechText.value)
    }

    @Test
    fun testSpeakEvent_WhenDisabled_DoesNotSpeak() {
        fakeManager.updateSettings(DogVoiceSettings(isEnabled = false))

        fakeManager.speak(DogVoiceEvent.DOG_TAP)
        fakeManager.speak(DogVoiceEvent.WATER_RECORDED)

        assertTrue(fakeManager.spokenEvents.isEmpty())
        assertTrue(fakeManager.spokenTexts.isEmpty())
        assertFalse(fakeManager.isSpeaking.value)
    }

    @Test
    fun testTestVoice_BypassesEnabledCheck() {
        fakeManager.updateSettings(DogVoiceSettings(isEnabled = false))

        fakeManager.testVoice()

        assertEquals(1, fakeManager.spokenTexts.size)
        assertEquals("Test Voice", fakeManager.spokenTexts[0])
        assertTrue(fakeManager.isSpeaking.value)
    }

    @Test
    fun testResolveBestVoice_ReturnsOptimalOfflineVoice() {
        val zhResolution = fakeManager.resolveBestVoice(isEnglish = false)
        assertEquals(DogVoiceResolver.VOICE_ZH_TW_PRIMARY, zhResolution.voiceName)
        assertEquals(VoiceResolutionTier.PRIMARY_LOCAL, zhResolution.resolutionTier)
        assertTrue(zhResolution.isOffline)

        val enResolution = fakeManager.resolveBestVoice(isEnglish = true)
        assertEquals(DogVoiceResolver.VOICE_EN_US_PRIMARY, enResolution.voiceName)
        assertEquals(VoiceResolutionTier.PRIMARY_LOCAL, enResolution.resolutionTier)
        assertTrue(enResolution.isOffline)
    }

    @Test
    fun testUserCustomVolumeAndSpeechRate() {
        repository.updateVolume(0.75f)
        repository.updateSpeechRate(1.10f)
        repository.updatePitch(1.20f)

        val newSettings = repository.currentSettings
        fakeManager.updateSettings(newSettings)

        assertEquals(0.75f, fakeManager.settings.value.volume, 0.001f)
        assertEquals(1.10f, fakeManager.settings.value.speechRate, 0.001f)
        assertEquals(1.20f, fakeManager.settings.value.pitch, 0.001f)
    }

    @Test
    fun testSettingsRetentionAfterAppRestart() {
        repository.updateEnabled(false)
        repository.updateVolume(0.60f)
        repository.updateSpeechRate(0.85f)
        repository.updatePitch(1.15f)

        // Simulate new repository instance after app restart
        val restartedRepo = DogVoiceRepository(context, "test_manager_prefs")
        assertFalse(restartedRepo.currentSettings.isEnabled)
        assertEquals(0.60f, restartedRepo.currentSettings.volume, 0.001f)
        assertEquals(0.85f, restartedRepo.currentSettings.speechRate, 0.001f)
        assertEquals(1.15f, restartedRepo.currentSettings.pitch, 0.001f)
    }

    @Test
    fun testStopAndShutdown_ClearsSpeakingState() {
        fakeManager.speak(DogVoiceEvent.WATER_RECORDED)
        assertTrue(fakeManager.isSpeaking.value)

        fakeManager.stop()
        assertFalse(fakeManager.isSpeaking.value)
        assertNull(fakeManager.currentSpeechText.value)

        fakeManager.speak(DogVoiceEvent.WATER_GOAL_COMPLETED)
        fakeManager.shutdown()
        assertFalse(fakeManager.isSpeaking.value)
        assertNull(fakeManager.currentSpeechText.value)
        assertTrue(fakeManager.spokenEvents.isEmpty())
    }
}
