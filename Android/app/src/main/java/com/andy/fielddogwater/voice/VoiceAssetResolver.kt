package com.andy.fielddogwater.voice

import android.content.Context
import android.content.res.AssetFileDescriptor
import android.content.res.AssetManager
import android.util.Log
import java.io.InputStream

/**
 * Resolves companion dog voice audio assets from the app's assets folder.
 * Default directory is "voices" (corresponding to assets/voices/).
 * Supported formats in priority order: .m4a, .ogg, .aac, .mp3, .wav.
 */
open class VoiceAssetResolver(
    private val context: Context,
    val baseDir: String = DEFAULT_VOICES_DIR,
    private val injectedAssetNames: Set<String>? = null
) {
    companion object {
        const val DEFAULT_VOICES_DIR = "voices"
        private const val TAG = "VoiceAssetResolver"

        /**
         * Supported audio extensions for pluggable assets in priority order.
         */
        val SUPPORTED_EXTENSIONS = listOf(".m4a", ".ogg", ".aac", ".mp3", ".wav")
    }

    private val assetManager: AssetManager = context.assets

    @Volatile
    private var cachedAvailableAssets: Set<String>? = null

    /**
     * Sanitized asset subfolder path without leading/trailing slashes.
     */
    val sanitizedDir: String = baseDir
        .removePrefix("/")
        .removePrefix("assets/")
        .trimEnd('/')

    /**
     * Clears internal directory listing cache (useful for testing or dynamic assets).
     */
    open fun clearCache() {
        cachedAvailableAssets = null
    }

    /**
     * Returns a cached set of asset filenames currently available in [baseDir].
     */
    open fun getAvailableAssetFilenames(): Set<String> {
        injectedAssetNames?.let { return it }
        return cachedAvailableAssets ?: synchronized(this) {
            cachedAvailableAssets ?: run {
                val list = try {
                    assetManager.list(sanitizedDir)?.toSet() ?: emptySet()
                } catch (e: Exception) {
                    Log.w(TAG, "Failed to list assets in '$sanitizedDir': ${e.message}")
                    emptySet()
                }
                cachedAvailableAssets = list
                list
            }
        }
    }

    /**
     * Resolves the relative asset path for a voice line ID (e.g., "by_greeting_01").
     * Supports language isolation:
     * - When isEnglish = true: checks English directory "voices/en/" (returns null if no English assets).
     * - When isEnglish = false: checks Chinese directory "voices/" (40 official Xiaoyi assets).
     * Returns null if no matching audio file exists.
     */
    open fun resolveAssetPath(lineId: String): String? = resolveAssetPath(lineId, isEnglish = false)

    open fun resolveAssetPath(lineId: String, isEnglish: Boolean): String? {
        if (lineId.isBlank()) return null

        val candidateNames = mutableListOf<String>()

        // 1. Check filename declared in DogVoiceCatalog
        val catalogLine = DogVoiceCatalog.findLine(lineId)
        if (catalogLine != null) {
            candidateNames.add(catalogLine.audioFileName)
        }

        // 2. Check supported audio extensions
        for (ext in SUPPORTED_EXTENSIONS) {
            val candidate = "$lineId$ext"
            if (!candidateNames.contains(candidate)) {
                candidateNames.add(candidate)
            }
        }

        if (isEnglish) {
            // Strictly isolated English assets folder (e.g., voices/en/)
            val enDir = if (sanitizedDir.isEmpty()) "en" else "$sanitizedDir/en"
            for (candidate in candidateNames) {
                val fullPath = "$enDir/$candidate"
                if (probeAssetExistence(fullPath)) {
                    return fullPath
                }
            }
            return null
        }

        // Chinese / Default assets in sanitizedDir (voices/)
        val available = getAvailableAssetFilenames()
        for (candidate in candidateNames) {
            if (available.contains(candidate)) {
                return buildRelativePath(candidate)
            }
        }

        // Fallback: If cache is empty (e.g. Robolectric unlisted dir), try direct probe
        if (available.isEmpty() && injectedAssetNames == null) {
            for (candidate in candidateNames) {
                val fullPath = buildRelativePath(candidate)
                if (probeAssetExistence(fullPath)) {
                    return fullPath
                }
            }
        }

        return null
    }

    /**
     * Checks if a valid audio asset exists for the specified voice line ID and language.
     * Strictly isolates Chinese and English assets:
     * - In English, will NEVER return true for Chinese audio assets.
     */
    open fun hasAsset(lineId: String): Boolean = hasAsset(lineId, isEnglish = false)

    open fun hasAsset(lineId: String, isEnglish: Boolean): Boolean {
        return resolveAssetPath(lineId, isEnglish) != null
    }

    /**
     * Opens an [AssetFileDescriptor] for the resolved asset.
     * Returns null if the asset cannot be found or opened.
     */
    open fun openAssetFd(lineId: String): AssetFileDescriptor? = openAssetFd(lineId, isEnglish = false)

    open fun openAssetFd(lineId: String, isEnglish: Boolean): AssetFileDescriptor? {
        val path = resolveAssetPath(lineId, isEnglish) ?: return null
        return try {
            assetManager.openFd(path)
        } catch (e: Exception) {
            Log.w(TAG, "Cannot open AssetFileDescriptor for '$path': ${e.message}")
            null
        }
    }

    /**
     * Opens an [InputStream] for the resolved asset.
     * Returns null if the asset cannot be found or opened.
     */
    open fun openAssetStream(lineId: String): InputStream? = openAssetStream(lineId, isEnglish = false)

    open fun openAssetStream(lineId: String, isEnglish: Boolean): InputStream? {
        val path = resolveAssetPath(lineId, isEnglish) ?: return null
        return try {
            assetManager.open(path)
        } catch (e: Exception) {
            Log.w(TAG, "Cannot open InputStream for '$path': ${e.message}")
            null
        }
    }

    private fun buildRelativePath(filename: String): String {
        return if (sanitizedDir.isEmpty()) filename else "$sanitizedDir/$filename"
    }

    private fun probeAssetExistence(path: String): Boolean {
        return try {
            assetManager.open(path).use { true }
        } catch (_: Exception) {
            false
        }
    }
}
