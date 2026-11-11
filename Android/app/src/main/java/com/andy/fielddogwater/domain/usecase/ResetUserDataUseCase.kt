package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

/**
 * Resets all user local hydration records, custom drinks, unlocked achievements,
 * and challenge progress back to defaults, mirroring iOS resetAllLocalData().
 *
 * CRITICAL SAFETY REQUIREMENT:
 * This use case NEVER resets or touches Google Play Billing purchases or Pro entitlements.
 */
class ResetUserDataUseCase(
    private val waterRecordRepository: WaterRecordRepository,
    private val customDrinkRepository: CustomDrinkRepository,
    private val achievementRepository: AchievementRepository,
    private val challengeRepository: ChallengeRepository,
    private val userProfileRepository: UserProfileRepository,
    private val database: AppDatabase,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    suspend operator fun invoke() = withContext(ioDispatcher) {
        // 1. Clear all water records
        waterRecordRepository.clearAll()

        // 2. Clear all custom drinks
        customDrinkRepository.clearAll()

        // 3. Clear all unlocked achievements
        achievementRepository.clearAll()

        // 4. Clear all challenge progress
        challengeRepository.clearAll()

        // 5. Reset dogs: clear and reseed default companion (Little White Dog)
        database.unlockedDogDao().clearAll()
        database.unlockedDogDao().unlockDog(UnlockedDogEntity(DogCatalog.littleWhiteDog.id))
        database.awayDogDao().clearAll()

        // 6. Reset profile to default parameters while preserving onboardingCompleted
        val defaultProfile = UserProfileEntity(
            id = UserProfileEntity.DEFAULT_PROFILE_ID,
            dailyGoalMl = 2000.0,
            weightKg = 60.0,
            activityLevel = "moderate",
            onboardingCompleted = true,
            selectedDogId = DogCatalog.littleWhiteDog.id,
            selectedFieldId = "field_morning_paddy",
            currentStreak = 0,
            longestStreak = 0,
            lastHydrationDate = null,
            notificationsEnabled = true,
            volumeUnit = "ml",
            weightUnit = "kg",
            biologicalSex = null,
            totalGoalDays = 0,
            dogUnlockProgress = 0,
            countedGoalDatesJson = "[]",
            retroactiveDatesJson = "[]",
            pendingEncounterDogId = null,
            lastDogPenaltyDate = null,
            penaltyWindowsApplied = 0,
            lastCountedGoalDate = null
        )
        userProfileRepository.saveUserProfile(defaultProfile)
    }
}
