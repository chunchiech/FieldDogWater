package com.andy.fielddogwater.data.repository

import com.andy.fielddogwater.data.local.dao.UserProfileDao
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import java.time.LocalDate
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.withContext

/**
 * Every blocking Room call is dispatched to [ioDispatcher] (default [Dispatchers.IO])
 * so that no database access can ever run on the main thread. Room throws
 * IllegalStateException("Cannot access database on the main thread") otherwise.
 *
 * The dispatcher is injectable so tests can supply a deterministic one.
 */
class UserProfileRepository(
    private val userProfileDao: UserProfileDao,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    fun getUserProfileFlow(): Flow<UserProfileEntity?> = userProfileDao.getProfileFlow()

    suspend fun getUserProfile(): UserProfileEntity = withContext(ioDispatcher) {
        val existing = userProfileDao.getProfile()
        if (existing != null) return@withContext existing
        val defaultProfile = UserProfileEntity()
        userProfileDao.insertOrUpdate(defaultProfile)
        defaultProfile
    }

    suspend fun saveUserProfile(profile: UserProfileEntity) = withContext(ioDispatcher) {
        userProfileDao.insertOrUpdate(profile)
    }

    suspend fun updateDailyGoal(dailyGoalMl: Double) {
        val current = getUserProfile()
        withContext(ioDispatcher) {
            userProfileDao.insertOrUpdate(current.copy(dailyGoalMl = dailyGoalMl))
        }
    }

    suspend fun updateVolumeUnit(volumeUnit: String) = withContext(ioDispatcher) {
        val current = getUserProfile()
        userProfileDao.insertOrUpdate(current.copy(volumeUnit = volumeUnit))
    }

    suspend fun updateWeightUnit(weightUnit: String) = withContext(ioDispatcher) {
        val current = getUserProfile()
        userProfileDao.insertOrUpdate(current.copy(weightUnit = weightUnit))
    }

    suspend fun updateWeightAndActivity(
        weightKg: Double,
        weightUnit: String,
        activityLevel: String,
        dailyGoalMl: Double
    ) = withContext(ioDispatcher) {
        val current = getUserProfile()
        userProfileDao.insertOrUpdate(
            current.copy(
                weightKg = weightKg,
                weightUnit = weightUnit,
                activityLevel = activityLevel,
                dailyGoalMl = dailyGoalMl
            )
        )
    }

    suspend fun completeOnboarding(weightKg: Double, activityLevel: String, dailyGoalMl: Double) {
        val current = getUserProfile()
        withContext(ioDispatcher) {
            userProfileDao.insertOrUpdate(
                current.copy(
                    weightKg = weightKg,
                    activityLevel = activityLevel,
                    dailyGoalMl = dailyGoalMl,
                    onboardingCompleted = true
                )
            )
        }
    }

    suspend fun recordGoalCounted(dateStr: String, pendingDogId: String?) {
        val current = getUserProfile()
        val newStreak = if (current.currentStreak == 0) 1 else current.currentStreak
        val newLongest = maxOf(current.longestStreak, newStreak)
        withContext(ioDispatcher) {
            userProfileDao.insertOrUpdate(
                current.copy(
                    lastCountedGoalDate = dateStr,
                    totalGoalDays = current.totalGoalDays + 1,
                    currentStreak = newStreak,
                    longestStreak = newLongest,
                    pendingEncounterDogId = pendingDogId,
                    penaltyWindowsApplied = 0,
                    lastDogPenaltyDate = null
                )
            )
        }
    }

    suspend fun recordPenaltyWindowsApplied(windows: Int, penaltyDate: String) {
        val current = getUserProfile()
        withContext(ioDispatcher) {
            userProfileDao.insertOrUpdate(
                current.copy(
                    penaltyWindowsApplied = windows,
                    lastDogPenaltyDate = penaltyDate
                )
            )
        }
    }

    suspend fun clearPendingEncounterDog() {
        val current = getUserProfile()
        withContext(ioDispatcher) {
            userProfileDao.insertOrUpdate(
                current.copy(
                    pendingEncounterDogId = null
                )
            )
        }
    }

    @Deprecated("Monthly free retroactive limit has been formally removed. Cooldown is managed by RecordCooldownManager.")
    suspend fun getRemainingFreeRetroactiveLogs(isPro: Boolean, nowMs: Long = System.currentTimeMillis()): Int {
        return if (isPro) Int.MAX_VALUE else 0
    }

    @Deprecated("Monthly free retroactive limit has been formally removed. Cooldown is managed by RecordCooldownManager.")
    suspend fun canPerformRetroactiveLog(isPro: Boolean, nowMs: Long = System.currentTimeMillis()): Boolean = true

    @Deprecated("Monthly free retroactive limit has been formally removed. Cooldown is managed by RecordCooldownManager.")
    suspend fun recordRetroactiveLogUsed(nowMs: Long = System.currentTimeMillis()) {
        // No-op: legacy monthly counter removed
    }

    suspend fun recordHistoricalGoalCounted(dateStr: String, pendingDogId: String?) = withContext(ioDispatcher) {
        val current = getUserProfile()
        val countedList = parseStringListJson(current.countedGoalDatesJson).toMutableList()
        if (!countedList.contains(dateStr)) {
            countedList.add(dateStr)
        }
        userProfileDao.insertOrUpdate(
            current.copy(
                totalGoalDays = current.totalGoalDays + 1,
                dogUnlockProgress = current.dogUnlockProgress + 1,
                countedGoalDatesJson = "[${countedList.joinToString(",") { "\"$it\"" }}]",
                pendingEncounterDogId = pendingDogId ?: current.pendingEncounterDogId,
                lastCountedGoalDate = dateStr
            )
        )
    }

    private fun parseRetroactiveDates(json: String): List<Long> {
        val trimmed = json.trim()
        if (trimmed.isEmpty() || trimmed == "[]") return emptyList()
        return trimmed.removeSurrounding("[", "]").split(",").mapNotNull { it.trim().toLongOrNull() }
    }

    private fun parseStringListJson(json: String): List<String> {
        val trimmed = json.trim()
        if (trimmed.isEmpty() || trimmed == "[]") return emptyList()
        return trimmed.removeSurrounding("[", "]").split(",")
            .map { it.trim().removeSurrounding("\"") }
            .filter { it.isNotBlank() }
    }
}
