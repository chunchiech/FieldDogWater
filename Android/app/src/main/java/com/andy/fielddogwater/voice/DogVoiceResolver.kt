package com.andy.fielddogwater.voice

import android.speech.tts.TextToSpeech
import android.speech.tts.Voice
import java.util.Locale

/**
 * Resolution tiers representing the fallback order for companion dog voices.
 */
enum class VoiceResolutionTier {
    PRIMARY_LOCAL,          // cmn-tw-x-ctc-local (ZH) or en-us-x-sfg-local (EN)
    SECONDARY_LOCAL,        // cmn-cn-x-ccc-local (ZH) or high-quality local en-US (EN)
    TERTIARY_FEMALE_LOCAL,  // other local Chinese female (ZH) or other local female (EN)
    TERTIARY_ANY_LOCAL,     // other local Chinese (ZH) or other local en-US (EN)
    SYSTEM_LOCALE_FALLBACK  // system default Locale (no explicit Voice object selected)
}

/**
 * Result of the voice resolution process.
 */
data class VoiceResolutionResult(
    val voice: Voice?,
    val fallbackLocale: Locale,
    val resolutionTier: VoiceResolutionTier,
    val voiceName: String,
    val localeTag: String,
    val isOffline: Boolean
)

/**
 * Resolves the optimal companion dog voice following strict multi-tiered fallback rules:
 *
 * Chinese:
 * 1) cmn-tw-x-ctc-local (Offline Taiwan sweet female voice)
 * 2) cmn-cn-x-ccc-local (Offline Mainland gentle female voice, closest to Lanlan timbre)
 * 3) Available other local Chinese female voices
 * 4) Any other local Chinese voice
 * 5) System default Chinese (Locale.TRADITIONAL_CHINESE)
 *
 * English:
 * 1) en-us-x-sfg-local (Offline US neural natural female voice)
 * 2) Available high-quality local en-US female voice
 * 3) Any other local en-US voice
 * 4) System default English (Locale.US)
 */
object DogVoiceResolver {
    const val VOICE_ZH_TW_PRIMARY = "cmn-tw-x-ctc-local"
    const val VOICE_ZH_CN_SECONDARY = "cmn-cn-x-ccc-local"
    const val VOICE_EN_US_PRIMARY = "en-us-x-sfg-local"

    fun resolveVoice(voices: Set<Voice>?, isEnglish: Boolean): VoiceResolutionResult {
        if (voices.isNullOrEmpty()) {
            val fallbackLocale = if (isEnglish) Locale.US else Locale.TRADITIONAL_CHINESE
            return VoiceResolutionResult(
                voice = null,
                fallbackLocale = fallbackLocale,
                resolutionTier = VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK,
                voiceName = "System Default (${fallbackLocale.displayName})",
                localeTag = fallbackLocale.displayName,
                isOffline = true
            )
        }

        return if (isEnglish) {
            resolveEnglishVoice(voices)
        } else {
            resolveChineseVoice(voices)
        }
    }

    private fun resolveChineseVoice(voices: Set<Voice>): VoiceResolutionResult {
        fun isInstalled(v: Voice): Boolean {
            val feats = v.features
            return feats == null || !feats.contains("notInstalled")
        }

        // 1. Primary: cmn-tw-x-ctc-local (Offline Taiwan sweet female voice)
        val primary = voices.firstOrNull { v ->
            v.name.equals(VOICE_ZH_TW_PRIMARY, ignoreCase = true) &&
                    !v.isNetworkConnectionRequired &&
                    isInstalled(v)
        }
        if (primary != null) {
            return VoiceResolutionResult(
                voice = primary,
                fallbackLocale = Locale.TRADITIONAL_CHINESE,
                resolutionTier = VoiceResolutionTier.PRIMARY_LOCAL,
                voiceName = primary.name,
                localeTag = primary.locale.toLanguageTag(),
                isOffline = true
            )
        }

        // 2. Secondary: cmn-cn-x-ccc-local (Offline Mainland gentle female voice)
        val secondary = voices.firstOrNull { v ->
            v.name.equals(VOICE_ZH_CN_SECONDARY, ignoreCase = true) &&
                    !v.isNetworkConnectionRequired &&
                    isInstalled(v)
        }
        if (secondary != null) {
            return VoiceResolutionResult(
                voice = secondary,
                fallbackLocale = Locale.SIMPLIFIED_CHINESE,
                resolutionTier = VoiceResolutionTier.SECONDARY_LOCAL,
                voiceName = secondary.name,
                localeTag = secondary.locale.toLanguageTag(),
                isOffline = true
            )
        }

        fun isChineseLocale(v: Voice): Boolean {
            val lang = v.locale.language.lowercase()
            val tag = v.locale.toLanguageTag().lowercase()
            return lang == "zh" || lang == "cmn" || lang == "yue" || tag.startsWith("zh")
        }

        fun isFemaleLikely(v: Voice): Boolean {
            val name = v.name.lowercase()
            val femaleKeywords = listOf("female", "woman", "girl", "cte", "cce", "ssa", "yuc", "yue", "f00")
            val maleKeywords = listOf("male", "man", "boy", "ctd", "ccd", "m00")
            if (maleKeywords.any { name.contains(it) }) return false
            if (femaleKeywords.any { name.contains(it) }) return true
            return v.features?.any { it.contains("gender=female", ignoreCase = true) } == true
        }

        // 3. Tertiary: Other local Chinese female voices
        val localChineseFemale = voices.filter { v ->
            isChineseLocale(v) &&
                    !v.isNetworkConnectionRequired &&
                    isInstalled(v) &&
                    isFemaleLikely(v)
        }.sortedWith(
            compareByDescending<Voice> { it.locale.country.equals("TW", ignoreCase = true) }
                .thenByDescending { it.quality }
                .thenBy { it.latency }
        ).firstOrNull()

        if (localChineseFemale != null) {
            return VoiceResolutionResult(
                voice = localChineseFemale,
                fallbackLocale = if (localChineseFemale.locale.country.equals("TW", ignoreCase = true)) Locale.TRADITIONAL_CHINESE else Locale.CHINESE,
                resolutionTier = VoiceResolutionTier.TERTIARY_FEMALE_LOCAL,
                voiceName = localChineseFemale.name,
                localeTag = localChineseFemale.locale.toLanguageTag(),
                isOffline = true
            )
        }

        // 4. Any other local Chinese voice
        val anyLocalChinese = voices.filter { v ->
            isChineseLocale(v) &&
                    !v.isNetworkConnectionRequired &&
                    isInstalled(v)
        }.sortedWith(
            compareByDescending<Voice> { it.locale.country.equals("TW", ignoreCase = true) }
                .thenByDescending { it.quality }
        ).firstOrNull()

        if (anyLocalChinese != null) {
            return VoiceResolutionResult(
                voice = anyLocalChinese,
                fallbackLocale = if (anyLocalChinese.locale.country.equals("TW", ignoreCase = true)) Locale.TRADITIONAL_CHINESE else Locale.CHINESE,
                resolutionTier = VoiceResolutionTier.TERTIARY_ANY_LOCAL,
                voiceName = anyLocalChinese.name,
                localeTag = anyLocalChinese.locale.toLanguageTag(),
                isOffline = true
            )
        }

        // 5. Fallback to system default TRADITIONAL_CHINESE
        return VoiceResolutionResult(
            voice = null,
            fallbackLocale = Locale.TRADITIONAL_CHINESE,
            resolutionTier = VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK,
            voiceName = "System Default (${Locale.TRADITIONAL_CHINESE.displayName})",
            localeTag = Locale.TRADITIONAL_CHINESE.displayName,
            isOffline = true
        )
    }

    private fun resolveEnglishVoice(voices: Set<Voice>): VoiceResolutionResult {
        fun isInstalled(v: Voice): Boolean {
            val feats = v.features
            return feats == null || !feats.contains("notInstalled")
        }

        // 1. Primary: en-us-x-sfg-local (Offline Google Assistant style female voice)
        val primary = voices.firstOrNull { v ->
            v.name.equals(VOICE_EN_US_PRIMARY, ignoreCase = true) &&
                    !v.isNetworkConnectionRequired &&
                    isInstalled(v)
        }
        if (primary != null) {
            return VoiceResolutionResult(
                voice = primary,
                fallbackLocale = Locale.US,
                resolutionTier = VoiceResolutionTier.PRIMARY_LOCAL,
                voiceName = primary.name,
                localeTag = primary.locale.toLanguageTag(),
                isOffline = true
            )
        }

        fun isEnUs(v: Voice): Boolean {
            val tag = v.locale.toLanguageTag().lowercase()
            val lang = v.locale.language.lowercase()
            val country = v.locale.country.lowercase()
            return tag == "en-us" || (lang == "en" && country == "us")
        }

        fun isFemaleLikely(v: Voice): Boolean {
            val name = v.name.lowercase()
            val femaleKeywords = listOf("female", "woman", "girl", "sfg", "iog", "tpc", "f00")
            val maleKeywords = listOf("male", "man", "boy", "iol", "tpd", "m00")
            if (maleKeywords.any { name.contains(it) }) return false
            if (femaleKeywords.any { name.contains(it) }) return true
            return v.features?.any { it.contains("gender=female", ignoreCase = true) } == true
        }

        // 2. High-quality offline en-US female voice
        val highQualityFemale = voices.filter { v ->
            isEnUs(v) &&
                    !v.isNetworkConnectionRequired &&
                    isInstalled(v) &&
                    isFemaleLikely(v)
        }.sortedWith(
            compareByDescending<Voice> { it.quality }
                .thenBy { it.latency }
        ).firstOrNull()

        if (highQualityFemale != null) {
            return VoiceResolutionResult(
                voice = highQualityFemale,
                fallbackLocale = Locale.US,
                resolutionTier = VoiceResolutionTier.SECONDARY_LOCAL,
                voiceName = highQualityFemale.name,
                localeTag = highQualityFemale.locale.toLanguageTag(),
                isOffline = true
            )
        }

        // 3. Any high quality offline en-US voice
        val anyLocalEnUs = voices.filter { v ->
            isEnUs(v) &&
                    !v.isNetworkConnectionRequired &&
                    isInstalled(v)
        }.sortedByDescending { it.quality }.firstOrNull()

        if (anyLocalEnUs != null) {
            return VoiceResolutionResult(
                voice = anyLocalEnUs,
                fallbackLocale = Locale.US,
                resolutionTier = VoiceResolutionTier.TERTIARY_ANY_LOCAL,
                voiceName = anyLocalEnUs.name,
                localeTag = anyLocalEnUs.locale.toLanguageTag(),
                isOffline = true
            )
        }

        // 4. Fallback to system default Locale.US
        return VoiceResolutionResult(
            voice = null,
            fallbackLocale = Locale.US,
            resolutionTier = VoiceResolutionTier.SYSTEM_LOCALE_FALLBACK,
            voiceName = "System Default (${Locale.US.displayName})",
            localeTag = Locale.US.displayName,
            isOffline = true
        )
    }

    fun resolveBestVoice(ttsInstance: TextToSpeech?, isEnglish: Boolean): VoiceResolutionResult {
        if (ttsInstance == null) {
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

        val voices = try {
            ttsInstance.voices
        } catch (e: Throwable) {
            null
        }

        return resolveVoice(voices, isEnglish)
    }
}
