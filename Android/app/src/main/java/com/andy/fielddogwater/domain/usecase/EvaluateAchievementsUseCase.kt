package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.AchievementCatalog
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.model.Achievement
import com.andy.fielddogwater.domain.model.AchievementMetricType
import com.andy.fielddogwater.domain.model.Dog
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

data class UnlockedAchievementReward(
    val achievement: Achievement,
    val rewardDog: Dog?
)

class EvaluateAchievementsUseCase(
    private val achievementRepository: AchievementRepository,
    private val challengeRepository: ChallengeRepository,
    private val dogRepository: DogRepository,
    private val userProfileRepository: UserProfileRepository,
    private val waterRecordRepository: WaterRecordRepository,
    private val isPremiumUserProvider: () -> Boolean = { false },
    private val customDrinksCountProvider: suspend () -> Int = { 0 },
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    suspend operator fun invoke(): List<UnlockedAchievementReward> = withContext(ioDispatcher) {
        val profile = userProfileRepository.getUserProfile()
        val allRecords = waterRecordRepository.getAllRecordsSync()
        val unlockedDogIds = dogRepository.getUnlockedDogIdsSync().toSet()
        val alreadyUnlockedAchIds = achievementRepository.getAllUnlockedAchievementIds().toSet()
        val challenges = challengeRepository.getAllChallengeProgress()
        val completedChallengesCount = challenges.count { it.isCompleted }

        val totalGoalDays = profile.totalGoalDays
        val currentStreak = profile.currentStreak
        val longestStreak = profile.longestStreak
        val effectiveStreak = maxOf(currentStreak, longestStreak)
        val totalDrinksCount = allRecords.size
        val totalLiters = allRecords.sumOf { it.hydrationAmountMl } / 1000.0
        val customDrinksCount = customDrinksCountProvider()
        val isPremium = isPremiumUserProvider()

        val newlyUnlocked = mutableListOf<UnlockedAchievementReward>()
        val currentUnlockedDogIds = unlockedDogIds.toMutableSet()
        val currentUnlockedAchIds = alreadyUnlockedAchIds.toMutableSet()

        for (ach in AchievementCatalog.allAchievements) {
            if (currentUnlockedAchIds.contains(ach.id)) continue
            if (ach.premiumRequired && !isPremium) continue

            val shouldUnlock = when (ach.metricType) {
                AchievementMetricType.FIRST_GOAL -> totalGoalDays >= 1 || profile.lastCountedGoalDate != null
                AchievementMetricType.GOAL_DAYS -> totalGoalDays >= ach.requiredValue.toInt()
                AchievementMetricType.STREAK_DAYS -> effectiveStreak >= ach.requiredValue.toInt()
                AchievementMetricType.DRINKS_COUNT -> totalDrinksCount >= ach.requiredValue.toInt()
                AchievementMetricType.DOGS_COLLECTED -> currentUnlockedDogIds.size >= ach.requiredValue.toInt()
                AchievementMetricType.FIRST_DRINK -> totalDrinksCount >= 1
                AchievementMetricType.FIRST_GOAL_REACHED -> totalGoalDays >= 1 || profile.lastCountedGoalDate != null
                AchievementMetricType.TOTAL_VOLUME_LITERS -> totalLiters >= ach.requiredValue
                AchievementMetricType.CHALLENGES_COMPLETED -> completedChallengesCount >= ach.requiredValue.toInt()
                AchievementMetricType.CUSTOM_DRINKS_CREATED -> customDrinksCount >= ach.requiredValue.toInt()
                AchievementMetricType.FIELDS_UNLOCKED -> false
            }

            if (shouldUnlock) {
                val success = achievementRepository.unlockAchievement(ach.id)
                if (success) {
                    currentUnlockedAchIds.add(ach.id)
                    var rewardDog: Dog? = null

                    if (ach.rewardDog) {
                        // Pick next available rural dog not yet in currentUnlockedDogIds
                        val candidate = DogCatalog.rewardDogs.firstOrNull { dog ->
                            !currentUnlockedDogIds.contains(dog.id)
                        }
                        if (candidate != null) {
                            dogRepository.unlockDog(candidate.id)
                            currentUnlockedDogIds.add(candidate.id)
                            rewardDog = candidate
                        }
                    }

                    newlyUnlocked.add(UnlockedAchievementReward(ach, rewardDog))
                }
            }
        }

        newlyUnlocked
    }
}
