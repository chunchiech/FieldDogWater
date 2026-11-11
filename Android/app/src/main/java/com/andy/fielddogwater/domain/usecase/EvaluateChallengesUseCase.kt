package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.ChallengeCatalog
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.model.Challenge
import com.andy.fielddogwater.domain.model.Dog
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

data class CompletedChallengeReward(
    val challenge: Challenge,
    val rewardDog: Dog?
)

class EvaluateChallengesUseCase(
    private val challengeRepository: ChallengeRepository,
    private val dogRepository: DogRepository,
    private val userProfileRepository: UserProfileRepository,
    private val isPremiumUserProvider: () -> Boolean = { false },
    private val ioDispatcher: kotlinx.coroutines.CoroutineDispatcher = Dispatchers.IO
) {
    suspend operator fun invoke(): List<CompletedChallengeReward> = withContext(ioDispatcher) {
        val profile = userProfileRepository.getUserProfile()
        val currentStreak = profile.currentStreak
        val isPremium = isPremiumUserProvider()
        val existingProgressList = challengeRepository.getAllChallengeProgress().associateBy { it.challengeId }

        val newlyCompleted = mutableListOf<CompletedChallengeReward>()

        for (chal in ChallengeCatalog.allChallenges) {
            val existing = existingProgressList[chal.id]
            if (existing != null && existing.isCompleted) {
                // Already completed and rewarded, skip
                continue
            }

            // In iOS, locked challenges do not complete if user is not premium
            if (chal.premiumRequired && !isPremium) {
                // Keep progress tracking up to current streak for preview, but cannot complete
                val day = minOf(chal.durationDays, currentStreak)
                challengeRepository.upsertProgress(
                    challengeId = chal.id,
                    currentDay = day,
                    isCompleted = false
                )
                continue
            }

            // Streak-based progression matching iOS ChallengesView
            val currentDay = minOf(chal.durationDays, currentStreak)
            val isNowCompleted = currentDay >= chal.durationDays

            if (isNowCompleted) {
                challengeRepository.upsertProgress(
                    challengeId = chal.id,
                    currentDay = chal.durationDays,
                    isCompleted = true,
                    completedDate = System.currentTimeMillis()
                )

                var rewardDog: Dog? = null
                val rewardDogId = chal.rewardDogId
                if (!rewardDogId.isNullOrBlank()) {
                    dogRepository.unlockDog(rewardDogId)
                    rewardDog = DogCatalog.findDogById(rewardDogId)
                }

                newlyCompleted.add(CompletedChallengeReward(chal, rewardDog))
            } else {
                challengeRepository.upsertProgress(
                    challengeId = chal.id,
                    currentDay = currentDay,
                    isCompleted = false
                )
            }
        }

        newlyCompleted
    }
}
