package com.andy.fielddogwater.voice

import android.content.Context
import android.content.res.AssetFileDescriptor
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.PlaybackParams
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Audio player dedicated to companion dog voice clips.
 * Enforces single-instance playback to prevent overlapping, manages MediaPlayer lifecycle,
 * and handles playback speed, volume, and graceful error recovery.
 */
class DogVoiceAudioPlayer(
    private val context: Context,
    private val mainLooper: Looper = Looper.getMainLooper(),
    private val mediaPlayerFactory: () -> MediaPlayer = { MediaPlayer() }
) {
    companion object {
        private const val TAG = "DogVoiceAudioPlayer"
    }

    private val mainHandler = Handler(mainLooper)

    @Volatile
    private var activePlayer: MediaPlayer? = null
    private val isPlayingState = AtomicBoolean(false)

    val isPlaying: Boolean
        get() = isPlayingState.get()

    /**
     * Stops and releases any currently active MediaPlayer instance.
     * Guaranteed to prevent multiple players from overlapping.
     */
    @Synchronized
    fun stop() {
        activePlayer?.let { player ->
            try {
                if (player.isPlaying) {
                    player.stop()
                }
            } catch (e: Exception) {
                Log.w(TAG, "Exception while stopping MediaPlayer: ${e.message}")
            }
            try {
                player.reset()
            } catch (e: Exception) {
                Log.w(TAG, "Exception while resetting MediaPlayer: ${e.message}")
            }
            try {
                player.release()
            } catch (e: Exception) {
                Log.w(TAG, "Exception while releasing MediaPlayer: ${e.message}")
            }
        }
        activePlayer = null
        isPlayingState.set(false)
    }

    /**
     * Plays the audio asset for the given lineId using the provided VoiceAssetResolver.
     * Enforces language isolation: passes isEnglish flag to resolver.
     * Returns true if successfully prepared and playback started, false if playback cannot start.
     */
    @Synchronized
    fun play(
        lineId: String,
        resolver: VoiceAssetResolver,
        isEnglish: Boolean = false,
        volume: Float = 0.90f,
        speechRate: Float = 0.92f,
        onStart: (() -> Unit)? = null,
        onCompletion: (() -> Unit)? = null,
        onError: ((Exception?) -> Unit)? = null
    ): Boolean {
        // Enforce single active playback: cleanly stop and release any existing player
        stop()

        val assetPath = resolver.resolveAssetPath(lineId, isEnglish)
        if (assetPath == null) {
            Log.d(TAG, "No audio asset found for line: $lineId (isEnglish=$isEnglish)")
            return false
        }

        var player: MediaPlayer? = null
        var afd: AssetFileDescriptor? = null
        try {
            player = mediaPlayerFactory()

            // Configure audio attributes: Assistance sonification + Speech content
            val attributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()
            player.setAudioAttributes(attributes)

            // Attempt to load through AssetFileDescriptor first
            afd = resolver.openAssetFd(lineId, isEnglish)
            if (afd != null) {
                player.setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                try {
                    afd.close()
                } catch (_: Exception) {}
                afd = null
            } else {
                // If openFd fails (e.g. compressed asset or stream-only), extract to cache
                val cachedFile = cacheAssetToTempFile(resolver, lineId, assetPath, isEnglish)
                if (cachedFile != null) {
                    player.setDataSource(cachedFile.absolutePath)
                } else {
                    Log.w(TAG, "Unable to obtain file source for $assetPath")
                    try { player.reset() } catch (_: Exception) {}
                    try { player.release() } catch (_: Exception) {}
                    activePlayer = null
                    isPlayingState.set(false)
                    onError?.invoke(IOException("Unable to open audio asset stream for $assetPath"))
                    return false
                }
            }

            // Prepare synchronously to immediately detect unplayable codec or corrupt file
            player.prepare()

            // Apply volume (0.0f - 1.0f)
            val clampedVolume = volume.coerceIn(0f, 1f)
            player.setVolume(clampedVolume, clampedVolume)

            // Apply playback speed on supported Android versions (API 23+)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && speechRate > 0f) {
                try {
                    val params = player.playbackParams ?: PlaybackParams()
                    player.playbackParams = params.setSpeed(speechRate)
                } catch (e: Exception) {
                    Log.w(TAG, "Could not set PlaybackParams speed: ${e.message}")
                }
            }

            player.setOnCompletionListener {
                runOnMain {
                    isPlayingState.set(false)
                    stop()
                    onCompletion?.invoke()
                }
            }

            player.setOnErrorListener { _, what, extra ->
                Log.w(TAG, "MediaPlayer error callback: what=$what, extra=$extra")
                runOnMain {
                    isPlayingState.set(false)
                    stop()
                    onError?.invoke(RuntimeException("MediaPlayer error: what=$what, extra=$extra"))
                }
                true
            }

            player.start()
            isPlayingState.set(true)
            activePlayer = player

            runOnMain {
                onStart?.invoke()
            }
            return true
        } catch (e: Exception) {
            Log.w(TAG, "Failed to start audio playback for $assetPath: ${e.message}")
            try {
                afd?.close()
            } catch (_: Exception) {}
            try {
                player?.reset()
                player?.release()
            } catch (_: Exception) {}
            activePlayer = null
            isPlayingState.set(false)
            onError?.invoke(e)
            return false
        }
    }

    private fun cacheAssetToTempFile(resolver: VoiceAssetResolver, lineId: String, assetPath: String, isEnglish: Boolean = false): File? {
        return try {
            val extension = assetPath.substringAfterLast('.', "m4a")
            val cacheDir = File(context.cacheDir, "voice_cache").apply { mkdirs() }
            val tempFile = File(cacheDir, "$lineId.$extension")
            val stream = resolver.openAssetStream(lineId, isEnglish) ?: return null
            stream.use { input ->
                FileOutputStream(tempFile).use { output ->
                    input.copyTo(output)
                }
            }
            tempFile
        } catch (e: Exception) {
            Log.w(TAG, "Failed to cache asset stream for $lineId (isEnglish=$isEnglish)", e)
            null
        }
    }

    private fun runOnMain(block: () -> Unit) {
        if (Looper.myLooper() == mainLooper) {
            block()
        } else {
            mainHandler.post(block)
        }
    }

    /**
     * Completely releases the player and clears resources.
     */
    fun release() {
        stop()
    }
}
