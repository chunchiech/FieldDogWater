package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.model.Dog
import java.time.LocalDate
import java.time.temporal.ChronoUnit

class CheckFieldAwayUseCase(
    private val userProfileRepository: UserProfileRepository,
    private val dogRepository: DogRepository
) {
    /**
     * Checks if 10-day inactivity windows have elapsed since last effective Goal Day.
     * For each full 10-day window:
     * - Sends one active rural dog to the field (Away), UNLESS activeNormalDogs <= 1.
     * - Corgi is never sent away.
     * - If the dog sent away was current companion, auto-switches companion to an active dog.
     * - Avoids duplicate penalties for already processed windows.
     * Returns the list of dogs newly sent to Away during this check.
     */
    suspend operator fun invoke(today: LocalDate = LocalDate.now()): List<Dog> {
        val profile = userProfileRepository.getUserProfile()
        val lastGoalDateStr = profile.lastCountedGoalDate ?: return emptyList()

        val lastGoalDate = try {
            LocalDate.parse(lastGoalDateStr)
        } catch (_: Exception) {
            return emptyList()
        }

        val daysInactive = ChronoUnit.DAYS.between(lastGoalDate, today)
        if (daysInactive < 10) {
            return emptyList()
        }

        val totalWindows = (daysInactive / 10).toInt()
        val alreadyApplied = profile.penaltyWindowsApplied
        val newWindowsToApply = totalWindows - alreadyApplied

        if (newWindowsToApply <= 0) {
            return emptyList()
        }

        val newlyAwayDogs = mutableListOf<Dog>()
        var currentCompanionId = profile.selectedDogId

        for (w in 1..newWindowsToApply) {
            val unlockedIds = dogRepository.getUnlockedDogIdsSync()
            // Only normal rural dogs can be considered (Corgi is always excluded)
            val unlockedNormalIds = unlockedIds.filter { it != DogCatalog.corgiMiniatureDog.id }
            val awayIds = dogRepository.getAwayDogIdsSync().toSet()
            val activeNormalIds = unlockedNormalIds.filter { !awayIds.contains(it) }

            // Rule 9: Must retain at least 1 active companion normal dog!
            if (activeNormalIds.size <= 1) {
                break
            }

            // Choose candidate to send away:
            // Prefer dogs other than littleWhiteDog (default anchor), and prefer non-companion
            val candidatesWithoutWhite = activeNormalIds.filter { it != DogCatalog.littleWhiteDog.id }
            val targetId = if (candidatesWithoutWhite.isNotEmpty()) {
                candidatesWithoutWhite.firstOrNull { it != currentCompanionId } ?: candidatesWithoutWhite.first()
            } else {
                activeNormalIds.first()
            }

            dogRepository.sendDogToAway(targetId)
            val dog = DogCatalog.findDogById(targetId)
            newlyAwayDogs.add(dog)

            // If the dog sent away was companion, switch companion to another active dog
            if (currentCompanionId == targetId) {
                val remainingActive = activeNormalIds.filter { it != targetId }
                val fallbackId = remainingActive.firstOrNull() ?: DogCatalog.littleWhiteDog.id
                dogRepository.selectCompanionDog(fallbackId)
                currentCompanionId = fallbackId
            }
        }

        // Record windows applied to avoid re-penalizing the same window
        userProfileRepository.recordPenaltyWindowsApplied(totalWindows, today.toString())

        return newlyAwayDogs
    }
}
