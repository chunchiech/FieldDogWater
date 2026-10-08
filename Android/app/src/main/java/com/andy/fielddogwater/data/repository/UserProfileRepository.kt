package com.andy.fielddogwater.data.repository

import com.andy.fielddogwater.data.local.dao.UserProfileDao
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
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
        withContext(ioDispatcher) {
            userProfileDao.insertOrUpdate(
                current.copy(
                    lastCountedGoalDate = dateStr,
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
}
