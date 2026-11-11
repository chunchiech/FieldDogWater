package com.andy.fielddogwater.cooldown

import android.content.SharedPreferences
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import java.util.Locale

/**
 * Manages the unified 15-minute (900-second) hydration record creation cooldown.
 *
 * Rules:
 * - Free users share this cooldown across all record creation entry points:
 *   HomeScreen Quick Add Presets, QuickAddSheet Custom Amount, History Retroactive Add, etc.
 * - During active cooldown, free users can watch a Rewarded Ad once per cycle to unlock
 *   exactly 1 extra record allowance ([extraAdAllowance] = 1, [hasUsedAdBonus] = true).
 * - Watching the Rewarded Ad does NOT reset or extend the original cooldown timer.
 * - When the extra record is added, the 1 allowance is consumed, and the user continues
 *   waiting for the original cooldown timer to finish.
 * - Editing or deleting existing records NEVER consumes allowance or triggers cooldown.
 * - Premium (PRO) users have unlimited creations, zero cooldown, and no ads.
 * - When cooldown naturally expires ([System.currentTimeMillis] >= [expiryTimestamp]),
 *   all bonus flags and counters are reset.
 */
class RecordCooldownManager(
    private val prefs: SharedPreferences? = null,
    private val timeProvider: () -> Long = { System.currentTimeMillis() },
    coroutineScope: CoroutineScope? = null
) {
    companion object {
        const val COOLDOWN_DURATION_MS = 15 * 60 * 1000L // 900,000 ms = 900 seconds
        const val PREFS_NAME = "field_dog_water_cooldown_prefs"
        const val KEY_COOLDOWN_EXPIRY = "record_cooldown_expiry_timestamp"
        const val KEY_HAS_USED_AD_BONUS = "record_cooldown_has_used_ad_bonus"
        const val KEY_EXTRA_AD_ALLOWANCE = "record_cooldown_extra_ad_allowance"
    }

    private val lock = Any()

    private var expiryTimestamp: Long = prefs?.getLong(KEY_COOLDOWN_EXPIRY, 0L) ?: 0L
    private var inMemoryHasUsedBonus: Boolean = prefs?.getBoolean(KEY_HAS_USED_AD_BONUS, false) ?: false
    private var inMemoryExtraAllowance: Int = prefs?.getInt(KEY_EXTRA_AD_ALLOWANCE, 0) ?: 0

    private val _isCoolingDown = MutableStateFlow(false)
    val isCoolingDown: StateFlow<Boolean> = _isCoolingDown.asStateFlow()

    private val _remainingSeconds = MutableStateFlow(0)
    val remainingSeconds: StateFlow<Int> = _remainingSeconds.asStateFlow()

    private val _cooldownFormatted = MutableStateFlow("00:00")
    val cooldownFormatted: StateFlow<String> = _cooldownFormatted.asStateFlow()

    private val _hasUsedAdBonus = MutableStateFlow(inMemoryHasUsedBonus)
    val hasUsedAdBonus: StateFlow<Boolean> = _hasUsedAdBonus.asStateFlow()

    private val _extraAdAllowance = MutableStateFlow(inMemoryExtraAllowance)
    val extraAdAllowance: StateFlow<Int> = _extraAdAllowance.asStateFlow()

    private var tickerJob: Job? = null

    init {
        synchronized(lock) {
            updateStateLocked(timeProvider())
        }
        coroutineScope?.let { startTicker(it) }
    }

    /**
     * Starts the 1-second ticker to update [remainingSeconds] and [cooldownFormatted] live.
     */
    fun startTicker(scope: CoroutineScope) {
        tickerJob?.cancel()
        tickerJob = scope.launch(Dispatchers.Default) {
            while (isActive) {
                updateState()
                delay(1000L)
            }
        }
    }

    fun stopTicker() {
        tickerJob?.cancel()
        tickerJob = null
    }

    fun updateState(now: Long = timeProvider()) {
        synchronized(lock) {
            updateStateLocked(now)
        }
    }

    private fun updateStateLocked(now: Long) {
        if (expiryTimestamp <= 0L || now >= expiryTimestamp) {
            val wasCoolingDown = _isCoolingDown.value
            val hadBonusState = inMemoryHasUsedBonus || inMemoryExtraAllowance > 0
            expiryTimestamp = 0L
            inMemoryHasUsedBonus = false
            inMemoryExtraAllowance = 0
            _isCoolingDown.value = false
            _remainingSeconds.value = 0
            _cooldownFormatted.value = "00:00"
            _hasUsedAdBonus.value = false
            _extraAdAllowance.value = 0
            if (wasCoolingDown || hadBonusState) {
                persistStateLocked()
            }
        } else {
            _isCoolingDown.value = true
            val remMs = expiryTimestamp - now
            val remSec = ((remMs + 999) / 1000).toInt().coerceAtLeast(0)
            _remainingSeconds.value = remSec
            val minutes = remSec / 60
            val seconds = remSec % 60
            _cooldownFormatted.value = String.format(Locale.getDefault(), "%02d:%02d", minutes, seconds)
            _hasUsedAdBonus.value = inMemoryHasUsedBonus
            _extraAdAllowance.value = inMemoryExtraAllowance
        }
    }

    fun canAddNewRecord(isPro: Boolean, now: Long = timeProvider()): Boolean {
        if (isPro) return true
        synchronized(lock) {
            updateStateLocked(now)
            if (!_isCoolingDown.value) return true
            return inMemoryExtraAllowance > 0
        }
    }

    fun canWatchAdForExtraRecord(isPro: Boolean, now: Long = timeProvider()): Boolean {
        if (isPro) return false
        synchronized(lock) {
            updateStateLocked(now)
            return _isCoolingDown.value && !inMemoryHasUsedBonus && inMemoryExtraAllowance == 0
        }
    }

    /**
     * Grants 1 extra record allowance upon completing a Rewarded Ad.
     * Does NOT reset or extend the original cooldown expiry timestamp.
     */
    fun claimAdRewardForExtraRecord(isPro: Boolean, now: Long = timeProvider()): Boolean {
        if (isPro) return false
        synchronized(lock) {
            updateStateLocked(now)
            if (_isCoolingDown.value && !inMemoryHasUsedBonus) {
                inMemoryHasUsedBonus = true
                inMemoryExtraAllowance = 1
                _hasUsedAdBonus.value = true
                _extraAdAllowance.value = 1
                persistStateLocked()
                return true
            }
            return false
        }
    }

    /**
     * Called strictly after a new record is successfully persisted.
     * If user had an extra ad allowance, consumes 1 allowance while keeping original cooldown timer.
     * Otherwise, begins a new 900-second persistent cooldown.
     */
    fun onRecordAddedSuccessfully(isPro: Boolean, now: Long = timeProvider()) {
        if (isPro) return
        synchronized(lock) {
            updateStateLocked(now)
            if (inMemoryExtraAllowance > 0) {
                inMemoryExtraAllowance = maxOf(0, inMemoryExtraAllowance - 1)
                _extraAdAllowance.value = inMemoryExtraAllowance
                persistStateLocked()
                updateStateLocked(now)
            } else {
                expiryTimestamp = now + COOLDOWN_DURATION_MS
                inMemoryHasUsedBonus = false
                inMemoryExtraAllowance = 0
                _hasUsedAdBonus.value = false
                _extraAdAllowance.value = 0
                persistStateLocked()
                updateStateLocked(now)
            }
        }
    }

    private fun persistStateLocked() {
        prefs?.edit()
            ?.putLong(KEY_COOLDOWN_EXPIRY, expiryTimestamp)
            ?.putBoolean(KEY_HAS_USED_AD_BONUS, inMemoryHasUsedBonus)
            ?.putInt(KEY_EXTRA_AD_ALLOWANCE, inMemoryExtraAllowance)
            ?.apply()
    }

    // Testing helpers
    fun setCooldownExpiryForTesting(expiryMs: Long, hasUsedAdBonus: Boolean = false, extraAllowance: Int = 0) {
        synchronized(lock) {
            expiryTimestamp = expiryMs
            inMemoryHasUsedBonus = hasUsedAdBonus
            inMemoryExtraAllowance = extraAllowance
            persistStateLocked()
            updateStateLocked(timeProvider())
        }
    }

    fun resetForTesting() {
        synchronized(lock) {
            expiryTimestamp = 0L
            inMemoryHasUsedBonus = false
            inMemoryExtraAllowance = 0
            persistStateLocked()
            updateStateLocked(timeProvider())
        }
    }

    fun getExpiryTimestampForTesting(): Long {
        return synchronized(lock) { expiryTimestamp }
    }
}
