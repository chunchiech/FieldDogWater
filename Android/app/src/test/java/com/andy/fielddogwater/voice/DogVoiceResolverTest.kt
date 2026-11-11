package com.andy.fielddogwater.voice

import android.speech.tts.Voice
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.util.Locale

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class DogVoiceResolverTest {

    @Test
    fun testResolveChineseVoice_TaiwanPrimarySuccess() {
        val voices = setOf(
            Voice("cmn-tw-x-ctc-local", Locale.TRADITIONAL_CHINESE, 400, 200, false, setOf("networkTimeoutMs")),
            Voice("cmn-cn-x-ccc-local", Locale.SIMPLIFIED_CHINESE, 400, 200, false, setOf("networkTimeoutMs")),
            Voice("cmn-tw-x-ctd-local", Locale.TRADITIONAL_CHINESE, 400, 200, false, setOf("networkTimeoutMs"))
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = false)
        assertNotNull(result.voice)
        assertEquals("cmn-tw-x-ctc-local", result.voice?.name)
        assertEquals(VoiceResolutionTier.PRIMARY_LOCAL, result.resolutionTier)
        assertTrue(result.isOffline)
    }

    @Test
    fun testResolveChineseVoice_TaiwanMissing_FallbackToMainlandSecondary() {
        val voices = setOf(
            Voice("cmn-cn-x-ccc-local", Locale.SIMPLIFIED_CHINESE, 400, 200, false, setOf("networkTimeoutMs")),
            Voice("cmn-cn-x-ccd-local", Locale.SIMPLIFIED_CHINESE, 400, 200, false, setOf("networkTimeoutMs"))
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = false)
        assertNotNull(result.voice)
        assertEquals("cmn-cn-x-ccc-local", result.voice?.name)
        assertEquals(VoiceResolutionTier.SECONDARY_LOCAL, result.resolutionTier)
        assertEquals(Locale.SIMPLIFIED_CHINESE, result.fallbackLocale)
    }

    @Test
    fun testResolveChineseVoice_BothPrimarySecondaryMissing_FallbackToOtherLocalFemale() {
        val voices = setOf(
            Voice("cmn-tw-x-cte-local", Locale.TRADITIONAL_CHINESE, 400, 200, false, setOf("networkTimeoutMs")),
            Voice("cmn-tw-x-ctd-local", Locale.TRADITIONAL_CHINESE, 400, 200, false, setOf("networkTimeoutMs"))
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = false)
        assertNotNull(result.voice)
        assertEquals("cmn-tw-x-cte-local", result.voice?.name)
        assertEquals(VoiceResolutionTier.TERTIARY_FEMALE_LOCAL, result.resolutionTier)
    }

    @Test
    fun testResolveChineseVoice_AllChineseUnavailable_FallbackToSystemDefault() {
        val voices = setOf(
            Voice("en-us-x-sfg-local", Locale.US, 400, 200, false, emptySet()),
            Voice("ja-jp-x-htm-local", Locale.JAPAN, 400, 200, false, emptySet())
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = false)
        assertNull(result.voice)
        assertEquals(VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK, result.resolutionTier)
        assertEquals(Locale.TRADITIONAL_CHINESE, result.fallbackLocale)
    }

    @Test
    fun testResolveChineseVoice_EmptyVoices_FallbackToSystemDefault() {
        val result = DogVoiceResolver.resolveVoice(emptySet(), isEnglish = false)
        assertNull(result.voice)
        assertEquals(VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK, result.resolutionTier)
        assertEquals(Locale.TRADITIONAL_CHINESE, result.fallbackLocale)
    }

    @Test
    fun testResolveEnglishVoice_PrimarySuccess() {
        val voices = setOf(
            Voice("en-us-x-sfg-local", Locale.US, 400, 200, false, emptySet()),
            Voice("en-us-x-iog-local", Locale.US, 400, 200, false, emptySet())
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = true)
        assertNotNull(result.voice)
        assertEquals("en-us-x-sfg-local", result.voice?.name)
        assertEquals(VoiceResolutionTier.PRIMARY_LOCAL, result.resolutionTier)
    }

    @Test
    fun testResolveEnglishVoice_PrimaryMissing_FallbackToHighQualityLocalFemale() {
        val voices = setOf(
            Voice("en-us-x-iog-local", Locale.US, 400, 200, false, emptySet()),
            Voice("en-us-x-iol-local", Locale.US, 400, 200, false, emptySet())
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = true)
        assertNotNull(result.voice)
        assertEquals("en-us-x-iog-local", result.voice?.name)
        assertEquals(VoiceResolutionTier.SECONDARY_LOCAL, result.resolutionTier)
    }

    @Test
    fun testResolveEnglishVoice_AllEnglishUnavailable_FallbackToSystemDefault() {
        val voices = setOf(
            Voice("cmn-tw-x-ctc-local", Locale.TRADITIONAL_CHINESE, 400, 200, false, emptySet())
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = true)
        assertNull(result.voice)
        assertEquals(VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK, result.resolutionTier)
        assertEquals(Locale.US, result.fallbackLocale)
    }

    @Test
    fun testOfflineVoicePriority_RejectsNetworkVoicesWhenOfflineAvailable() {
        // ctc requires network, ccc is offline
        val voices = setOf(
            Voice("cmn-tw-x-ctc-local", Locale.TRADITIONAL_CHINESE, 400, 200, true, emptySet()),
            Voice("cmn-cn-x-ccc-local", Locale.SIMPLIFIED_CHINESE, 400, 200, false, emptySet())
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = false)
        assertNotNull(result.voice)
        assertEquals("cmn-cn-x-ccc-local", result.voice?.name)
        assertFalse(result.voice!!.isNetworkConnectionRequired)
    }

    @Test
    fun testNotInstalledFeature_IgnoredAsAvailable() {
        val voices = setOf(
            Voice("cmn-tw-x-ctc-local", Locale.TRADITIONAL_CHINESE, 400, 200, false, setOf("notInstalled")),
            Voice("cmn-cn-x-ccc-local", Locale.SIMPLIFIED_CHINESE, 400, 200, false, emptySet())
        )

        val result = DogVoiceResolver.resolveVoice(voices, isEnglish = false)
        assertNotNull(result.voice)
        assertEquals("cmn-cn-x-ccc-local", result.voice?.name)
    }
}
