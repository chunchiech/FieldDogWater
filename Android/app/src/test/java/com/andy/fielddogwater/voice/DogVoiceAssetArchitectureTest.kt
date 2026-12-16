package com.andy.fielddogwater.voice

import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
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
import java.io.FileDescriptor
import java.io.IOException
import java.io.InputStream
import java.util.Locale
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class DogVoiceAssetArchitectureTest {

    private lateinit var context: Context
    private lateinit var repository: DogVoiceRepository

    @Before
    fun setUp() {
        context = ApplicationProvider.getApplicationContext()
        val prefs = context.getSharedPreferences("test_asset_arch_prefs", Context.MODE_PRIVATE)
        prefs.edit().clear().commit()
        repository = DogVoiceRepository(context, "test_asset_arch_prefs")
    }

    // Helper to create a mock resolver that simulates existing audio files with valid byte streams
    private fun createStreamMockResolver(filenames: Set<String>): VoiceAssetResolver {
        return object : VoiceAssetResolver(context, injectedAssetNames = filenames) {
            override fun openAssetStream(lineId: String): InputStream? {
                val path = resolveAssetPath(lineId) ?: return null
                return "RIFFmockaudiodata".byteInputStream()
            }
        }
    }

    // MARK: - 1. Verification of all 40 Lines in DogVoiceCatalog

    @Test
    fun testAll40VoiceLinesExistInCatalog() {
        val allLines = DogVoiceCatalog.allLines
        assertEquals("Catalog must contain exactly 40 voice lines", 40, allLines.size)

        val uniqueIds = allLines.map { it.id }.toSet()
        assertEquals("All 40 line IDs must be unique", 40, uniqueIds.size)

        for (line in allLines) {
            assertTrue("ID '${line.id}' must start with 'by_'", line.id.startsWith("by_"))
            assertTrue("Zh subtitle in '${line.id}' must not be blank", line.subtitleZh.isNotBlank())
            assertTrue("En subtitle in '${line.id}' must not be blank", line.subtitleEn.isNotBlank())
            assertTrue("audioFileName in '${line.id}' must end with .m4a", line.audioFileName.endsWith(".m4a"))
            assertTrue("Priority in '${line.id}' must be positive", line.priority > 0)

            val found = DogVoiceCatalog.findLine(line.id)
            assertNotNull("Line '${line.id}' must be resolvable via findLine()", found)
            assertEquals(line, found)
        }
    }

    @Test
    fun testCategoryParityWithiOS() {
        assertEquals(5, DogVoiceCatalog.linesForCategory(VoiceCategory.GREETING).size)
        assertEquals(10, DogVoiceCatalog.linesForCategory(VoiceCategory.PETTING).size)
        assertEquals(8, DogVoiceCatalog.linesForCategory(VoiceCategory.DRINKING).size)
        assertEquals(6, DogVoiceCatalog.linesForCategory(VoiceCategory.REMINDER).size)
        assertEquals(5, DogVoiceCatalog.linesForCategory(VoiceCategory.CELEBRATION).size)
        assertEquals(6, DogVoiceCatalog.linesForCategory(VoiceCategory.SLEEP_WAKEUP).size)
    }

    // MARK: - 2. Verification of VoiceAssetResolver for all 40 IDs

    @Test
    fun testAll40VoiceLineIdsResolvableByVoiceAssetResolver() {
        val mockFilenames = DogVoiceCatalog.allLines.map { "${it.id}.m4a" }.toSet()
        val resolver = VoiceAssetResolver(
            context = context,
            baseDir = "voices",
            injectedAssetNames = mockFilenames
        )

        for (line in DogVoiceCatalog.allLines) {
            assertTrue("Resolver must recognize asset for ${line.id}", resolver.hasAsset(line.id))
            val path = resolver.resolveAssetPath(line.id)
            assertNotNull("Resolved path for ${line.id} must not be null", path)
            assertEquals("voices/${line.id}.m4a", path)
        }
    }

    @Test
    fun testVoiceAssetResolver_SupportedExtensionOrder() {
        val id = "by_greeting_01"

        // Test fallback through extensions in priority: .m4a > .ogg > .aac > .mp3 > .wav
        val resolverM4a = VoiceAssetResolver(context, injectedAssetNames = setOf("$id.m4a", "$id.mp3"))
        assertEquals("voices/$id.m4a", resolverM4a.resolveAssetPath(id))

        val resolverOgg = VoiceAssetResolver(context, injectedAssetNames = setOf("$id.ogg", "$id.mp3"))
        assertEquals("voices/$id.ogg", resolverOgg.resolveAssetPath(id))

        val resolverWav = VoiceAssetResolver(context, injectedAssetNames = setOf("$id.wav"))
        assertEquals("voices/$id.wav", resolverWav.resolveAssetPath(id))
    }

    // MARK: - 3. Asset Missing -> Safe Fallback to TTS (Zero Crash)

    @Test
    fun testAssetMissing_SafeFallbackToTts_NoCrash() {
        // Empty asset resolver simulating clean production state without local audio files
        val emptyResolver = VoiceAssetResolver(context, injectedAssetNames = emptySet())
        val manager = DefaultDogVoiceManager(
            context = context,
            repository = repository,
            assetResolver = emptyResolver
        )

        assertFalse(emptyResolver.hasAsset("by_greeting_01"))

        // Must execute cleanly without exception
        for (event in DogVoiceEvent.entries) {
            manager.speak(event)
        }
        manager.stop()
        manager.shutdown()
    }

    // MARK: - 4. Asset Present -> Plays via DogVoiceAudioPlayer

    @Test
    fun testAssetPresent_PlaysViaAudioPlayer() {
        var startCalled = false
        var stopCalledCount = 0

        val fakePlayer = object : MediaPlayer() {
            var isStarted = false
            override fun setDataSource(path: String?) {}
            override fun setDataSource(fd: FileDescriptor?, offset: Long, length: Long) {}
            override fun prepare() {}
            override fun start() { isStarted = true }
            override fun isPlaying(): Boolean = isStarted
            override fun stop() {
                isStarted = false
                stopCalledCount++
            }
            override fun reset() {}
            override fun release() {}
            override fun setAudioAttributes(attributes: AudioAttributes?) {}
            override fun setVolume(leftVolume: Float, rightVolume: Float) {}
        }

        val mockResolver = createStreamMockResolver(setOf("by_greeting_01.m4a"))

        val audioPlayer = DogVoiceAudioPlayer(
            context = context,
            mediaPlayerFactory = { fakePlayer }
        )

        val success = audioPlayer.play(
            lineId = "by_greeting_01",
            resolver = mockResolver,
            volume = 0.90f,
            speechRate = 0.92f,
            onStart = { startCalled = true }
        )

        assertTrue("Playback must return true when player successfully starts", success)
        assertTrue("start callback must be triggered", startCalled)
        assertTrue("Player must be started", fakePlayer.isStarted)
        assertTrue("isPlaying must report true", audioPlayer.isPlaying)

        audioPlayer.stop()
        assertFalse("isPlaying must report false after stop", audioPlayer.isPlaying)
        assertEquals(1, stopCalledCount)
    }

    // MARK: - 5. Corrupted / Bad Audio Asset -> Safe Fallback (No Crash)

    @Test
    fun testAssetCorruptedOrInvalidFormat_SafeFallbackToTts() {
        var errorInvoked = false

        // Player that throws an IOException on prepare(), simulating corrupt/unsupported audio format
        val corruptPlayer = object : MediaPlayer() {
            override fun setDataSource(path: String?) {}
            override fun setDataSource(fd: FileDescriptor?, offset: Long, length: Long) {}
            override fun prepare() {
                throw IOException("Corrupted audio header or invalid codec")
            }
            override fun reset() {}
            override fun release() {}
            override fun setAudioAttributes(attributes: AudioAttributes?) {}
        }

        val mockResolver = createStreamMockResolver(setOf("by_greeting_01.m4a"))

        val audioPlayer = DogVoiceAudioPlayer(
            context = context,
            mediaPlayerFactory = { corruptPlayer }
        )

        val success = audioPlayer.play(
            lineId = "by_greeting_01",
            resolver = mockResolver,
            onError = { errorInvoked = true }
        )

        assertFalse("play must return false on corrupted audio", success)
        assertTrue("onError must be called upon audio decoding failure", errorInvoked)
        assertFalse("Player must not remain in playing state", audioPlayer.isPlaying)

        // Verify DefaultDogVoiceManager gracefully falls back to TTS without crashing
        val manager = DefaultDogVoiceManager(
            context = context,
            repository = repository,
            assetResolver = mockResolver,
            audioPlayer = audioPlayer
        )

        // Triggering speech when audio file is corrupted must not throw
        manager.speak(DogVoiceEvent.DOG_TAP)
        manager.stop()
        manager.shutdown()
    }

    // MARK: - 6. Rapid Clicks Prevent Player Overlap & Memory Leak

    @Test
    fun testRapidClicks_PreventsPlayerOverlap() {
        val createdPlayersCount = AtomicInteger(0)
        val releasedPlayersCount = AtomicInteger(0)

        val audioPlayer = DogVoiceAudioPlayer(
            context = context,
            mediaPlayerFactory = {
                createdPlayersCount.incrementAndGet()
                object : MediaPlayer() {
                    override fun setDataSource(path: String?) {}
                    override fun setDataSource(fd: FileDescriptor?, offset: Long, length: Long) {}
                    override fun prepare() {}
                    override fun start() {}
                    override fun stop() {}
                    override fun reset() {}
                    override fun release() {
                        releasedPlayersCount.incrementAndGet()
                    }
                    override fun setAudioAttributes(attributes: AudioAttributes?) {}
                    override fun setVolume(leftVolume: Float, rightVolume: Float) {}
                }
            }
        )

        val mockResolver = createStreamMockResolver(setOf("by_petting_01.m4a"))

        // First click
        val firstPlay = audioPlayer.play("by_petting_01", mockResolver)
        assertTrue(firstPlay)
        assertEquals(1, createdPlayersCount.get())

        // Rapid second click: immediately stops and releases prior player
        val secondPlay = audioPlayer.play("by_petting_01", mockResolver)
        assertTrue(secondPlay)
        assertEquals(2, createdPlayersCount.get())
        assertEquals(1, releasedPlayersCount.get())

        // Stop clears remaining player
        audioPlayer.stop()
        assertEquals(2, releasedPlayersCount.get())
    }

    // MARK: - 7. Stop and Shutdown Clean Lifecycle

    @Test
    fun testStopAndShutdown_ReleasesAllResources() {
        val released = AtomicBoolean(false)
        val audioPlayer = DogVoiceAudioPlayer(
            context = context,
            mediaPlayerFactory = {
                object : MediaPlayer() {
                    override fun setDataSource(path: String?) {}
                    override fun setDataSource(fd: FileDescriptor?, offset: Long, length: Long) {}
                    override fun prepare() {}
                    override fun start() {}
                    override fun stop() {}
                    override fun reset() {}
                    override fun release() { released.set(true) }
                    override fun setAudioAttributes(attributes: AudioAttributes?) {}
                    override fun setVolume(leftVolume: Float, rightVolume: Float) {}
                }
            }
        )

        val mockResolver = createStreamMockResolver(setOf("by_reminder_01.m4a"))

        val manager = DefaultDogVoiceManager(
            context = context,
            repository = repository,
            assetResolver = mockResolver,
            audioPlayer = audioPlayer
        )

        val played = audioPlayer.play("by_reminder_01", mockResolver)
        assertTrue(played)

        manager.stop()
        assertFalse(manager.isSpeaking.value)
        assertNull(manager.currentSpeechText.value)

        manager.shutdown()
        assertFalse(manager.isSpeaking.value)
        assertNull(manager.currentSpeechText.value)
        assertEquals(DogVoiceStatus.UNINITIALIZED, manager.engineInfo.value.status)
        assertTrue("Audio player resources must be released on shutdown", released.get())
    }

    // MARK: - 8. Disabled Voice Suppresses Playback

    @Test
    fun testDisabledVoice_SuppressesBothAudioAndTts() {
        repository.updateEnabled(false)

        val mockResolver = createStreamMockResolver(setOf("by_greeting_01.m4a"))

        val manager = DefaultDogVoiceManager(
            context = context,
            repository = repository,
            assetResolver = mockResolver
        )

        manager.speak(DogVoiceEvent.DOG_TAP)
        assertFalse(manager.isSpeaking.value)
        assertNull(manager.currentSpeechText.value)

        val linePlayed = manager.speakLine("by_greeting_01")
        assertFalse(linePlayed)
    }

    // MARK: - 9. Phase 14 & Phase 16 Voice Test Parity & Bilingual Isolation

    @Test
    fun testTestVoiceLine_ChinesePlaysAsset_EnglishUsesTts() {
        val originalLocale = Locale.getDefault()
        try {
            val mockResolver = createStreamMockResolver(
                setOf("by_greeting_02.m4a", "by_petting_05.m4a", "by_drinking_03.m4a")
            )
            val audioPlayer = DogVoiceAudioPlayer(
                context = context,
                mediaPlayerFactory = {
                    object : MediaPlayer() {
                        override fun setDataSource(fd: FileDescriptor?, offset: Long, length: Long) {}
                        override fun prepare() {}
                        override fun start() {}
                        override fun stop() {}
                        override fun release() {}
                        override fun setAudioAttributes(attributes: AudioAttributes?) {}
                    }
                }
            )

            val manager = DefaultDogVoiceManager(
                context = context,
                repository = repository,
                assetResolver = mockResolver,
                audioPlayer = audioPlayer
            )

            // --- 1. Traditional Chinese: Must play Xiaoyi audio asset ---
            Locale.setDefault(Locale.TRADITIONAL_CHINESE)

            val resZhGreeting02 = manager.testVoiceLine("by_greeting_02")
            assertTrue("In Chinese, by_greeting_02 must play via asset", resZhGreeting02)
            assertTrue(manager.isSpeaking.value)
            assertEquals(DogVoiceCatalog.greeting02.subtitleZh, manager.currentSpeechText.value)

            val resZhPetting05 = manager.testVoiceLine("by_petting_05")
            assertTrue("In Chinese, by_petting_05 must play via asset", resZhPetting05)
            assertTrue(manager.isSpeaking.value)
            assertEquals(DogVoiceCatalog.petting05.subtitleZh, manager.currentSpeechText.value)

            val resZhDrinking03 = manager.testVoiceLine("by_drinking_03")
            assertTrue("In Chinese, by_drinking_03 must play via asset", resZhDrinking03)
            assertTrue(manager.isSpeaking.value)
            assertEquals(DogVoiceCatalog.drinking03.subtitleZh, manager.currentSpeechText.value)

            // --- 2. English: Must NEVER play Chinese asset, falls back to English TTS ---
            Locale.setDefault(Locale.US)

            // Verify resolver strictly isolates English assets
            assertFalse("Resolver must not return Chinese asset for English", mockResolver.hasAsset("by_greeting_02", isEnglish = true))
            assertFalse("Resolver must not return Chinese asset for English", mockResolver.hasAsset("by_petting_05", isEnglish = true))
            assertFalse("Resolver must not return Chinese asset for English", mockResolver.hasAsset("by_drinking_03", isEnglish = true))

            val resEnGreeting02 = manager.testVoiceLine("by_greeting_02")
            assertTrue("In English, by_greeting_02 must succeed via English TTS", resEnGreeting02)

            val resEnPetting05 = manager.testVoiceLine("by_petting_05")
            assertTrue("In English, by_petting_05 must succeed via English TTS", resEnPetting05)

            val resEnDrinking03 = manager.testVoiceLine("by_drinking_03")
            assertTrue("In English, by_drinking_03 must succeed via English TTS", resEnDrinking03)

            manager.stop()
            manager.shutdown()
        } finally {
            Locale.setDefault(originalLocale)
        }
    }

    @Test
    fun testTestVoiceLine_All6CategoriesAssetPlayback_ChineseAndEnglish() {
        val originalLocale = Locale.getDefault()
        try {
            val sampleLines = listOf(
                DogVoiceCatalog.greeting01.id,      // Greeting
                DogVoiceCatalog.petting01.id,       // Petting
                DogVoiceCatalog.drinking01.id,      // Drinking
                DogVoiceCatalog.reminder01.id,      // Reminder
                DogVoiceCatalog.celebration01.id,   // Celebration
                DogVoiceCatalog.sleep01.id          // SleepWakeup
            )
            val filenames = sampleLines.map { "$it.m4a" }.toSet()
            val mockResolver = createStreamMockResolver(filenames)
            val audioPlayer = DogVoiceAudioPlayer(
                context = context,
                mediaPlayerFactory = {
                    object : MediaPlayer() {
                        override fun setDataSource(fd: FileDescriptor?, offset: Long, length: Long) {}
                        override fun prepare() {}
                        override fun start() {}
                        override fun stop() {}
                        override fun release() {}
                        override fun setAudioAttributes(attributes: AudioAttributes?) {}
                    }
                }
            )

            val manager = DefaultDogVoiceManager(
                context = context,
                repository = repository,
                assetResolver = mockResolver,
                audioPlayer = audioPlayer
            )

            // Chinese: Plays asset
            Locale.setDefault(Locale.TRADITIONAL_CHINESE)
            for (lineId in sampleLines) {
                val played = manager.testVoiceLine(lineId)
                assertTrue("Sample line '$lineId' in Chinese must play via asset", played)
                val line = DogVoiceCatalog.findLine(lineId)
                assertEquals(line?.subtitleZh, manager.currentSpeechText.value)
            }

            // English: Isolated from Chinese asset
            Locale.setDefault(Locale.US)
            for (lineId in sampleLines) {
                assertFalse("Sample line '$lineId' in English must not use Chinese asset", mockResolver.hasAsset(lineId, isEnglish = true))
                val played = manager.testVoiceLine(lineId)
                assertTrue("Sample line '$lineId' in English must succeed via English TTS", played)
            }

            manager.shutdown()
        } finally {
            Locale.setDefault(originalLocale)
        }
    }

    @Test
    fun testTestVoiceLine_FallbackToTtsWhenAssetMissing() {
        val emptyResolver = createStreamMockResolver(emptySet())
        val manager = DefaultDogVoiceManager(
            context = context,
            repository = repository,
            assetResolver = emptyResolver
        )

        // Line exists in catalog, but asset is missing -> safe fallback
        val result = manager.testVoiceLine("by_greeting_02")
        assertTrue("testVoiceLine must return true on fallback", result)

        manager.shutdown()
    }

    @Test
    fun testTestVoice_BypassesDisabledSettingAndPlaysAsset() {
        val originalLocale = Locale.getDefault()
        try {
            Locale.setDefault(Locale.TRADITIONAL_CHINESE)
            repository.updateEnabled(false)

            val mockResolver = createStreamMockResolver(setOf("by_greeting_01.m4a", "by_greeting_02.m4a", "by_greeting_03.m4a", "by_greeting_04.m4a", "by_greeting_05.m4a"))
            val audioPlayer = DogVoiceAudioPlayer(
                context = context,
                mediaPlayerFactory = {
                    object : MediaPlayer() {
                        override fun setDataSource(fd: FileDescriptor?, offset: Long, length: Long) {}
                        override fun prepare() {}
                        override fun start() {}
                        override fun stop() {}
                        override fun release() {}
                        override fun setAudioAttributes(attributes: AudioAttributes?) {}
                    }
                }
            )

            val manager = DefaultDogVoiceManager(
                context = context,
                repository = repository,
                assetResolver = mockResolver,
                audioPlayer = audioPlayer
            )

            // When disabled in Chinese, testVoice must still play the asset
            manager.testVoice()
            assertTrue(manager.isSpeaking.value)
            assertEquals(DogVoiceCatalog.greeting01.subtitleZh, manager.currentSpeechText.value)

            manager.shutdown()
        } finally {
            Locale.setDefault(originalLocale)
        }
    }
}
