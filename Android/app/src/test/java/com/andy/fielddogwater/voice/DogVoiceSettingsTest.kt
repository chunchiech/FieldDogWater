package com.andy.fielddogwater.voice

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class DogVoiceSettingsTest {

    private lateinit var context: Context
    private lateinit var repository: DogVoiceRepository

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
        val prefs = context.getSharedPreferences("test_voice_prefs", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
        repository = DogVoiceRepository(context, "test_voice_prefs")
    }

    @Test
    fun testDefaultSettings() {
        val settings = repository.currentSettings
        assertTrue(settings.isEnabled)
        assertEquals(0.90f, settings.volume, 0.001f)
        assertEquals(0.92f, settings.speechRate, 0.001f)
        assertEquals(1.18f, settings.pitch, 0.001f)
    }

    @Test
    fun testUpdateEnabled_PersistsCorrectly() {
        repository.updateEnabled(false)
        assertFalse(repository.currentSettings.isEnabled)
        assertFalse(repository.settingsFlow.value.isEnabled)

        repository.updateEnabled(true)
        assertTrue(repository.currentSettings.isEnabled)
    }

    @Test
    fun testUpdateVolume_ClampsBetweenZeroAndOne() {
        repository.updateVolume(0.5f)
        assertEquals(0.5f, repository.currentSettings.volume, 0.001f)

        repository.updateVolume(-0.5f)
        assertEquals(0.0f, repository.currentSettings.volume, 0.001f)

        repository.updateVolume(1.8f)
        assertEquals(1.0f, repository.currentSettings.volume, 0.001f)
    }

    @Test
    fun testUpdateSpeechRate_ClampsBetweenPointEightAndOnePointTwo() {
        repository.updateSpeechRate(1.1f)
        assertEquals(1.1f, repository.currentSettings.speechRate, 0.001f)

        repository.updateSpeechRate(0.5f)
        assertEquals(0.8f, repository.currentSettings.speechRate, 0.001f)

        repository.updateSpeechRate(2.0f)
        assertEquals(1.2f, repository.currentSettings.speechRate, 0.001f)
    }

    @Test
    fun testUpdatePitch_ClampsBetweenPointFiveAndTwo() {
        repository.updatePitch(1.25f)
        assertEquals(1.25f, repository.currentSettings.pitch, 0.001f)

        repository.updatePitch(0.2f)
        assertEquals(0.5f, repository.currentSettings.pitch, 0.001f)

        repository.updatePitch(3.0f)
        assertEquals(2.0f, repository.currentSettings.pitch, 0.001f)
    }

    @Test
    fun testResetToDefault() {
        repository.updateEnabled(false)
        repository.updateVolume(0.3f)
        repository.updateSpeechRate(1.2f)
        repository.updatePitch(1.4f)

        repository.resetToDefault()
        val settings = repository.currentSettings
        assertTrue(settings.isEnabled)
        assertEquals(0.90f, settings.volume, 0.001f)
        assertEquals(0.92f, settings.speechRate, 0.001f)
        assertEquals(1.18f, settings.pitch, 0.001f)
    }
}
