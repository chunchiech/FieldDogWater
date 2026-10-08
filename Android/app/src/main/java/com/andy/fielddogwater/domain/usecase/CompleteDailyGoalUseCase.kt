package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.HydrationSummary
import java.time.LocalDate

sealed interface DailyGoalCompletionResult {
    /**
     * Daily hydration goal has not been reached yet (< 100%).
     */
    data object NotReached : DailyGoalCompletionResult

    /**
     * Daily hydration goal was reached, but today was already counted.
     * Drinking extra water on the same day never triggers a duplicate encounter or return.
     */
    data object AlreadyCountedToday : DailyGoalCompletionResult

    /**
     * An encounter was previously triggered but not yet adopted (e.g. app killed/restarted).
     * Restores state without double-counting the Goal Day.
     */
    data class PendingEncounter(val dog: Dog) : DailyGoalCompletionResult

    /**
     * First time reaching daily goal today with a new dog encounter.
     * If an away dog was also restored on this Goal Day, [returnedDog] will be non-null.
     */
    data class NewEncounter(val dog: Dog, val returnedDog: Dog? = null) : DailyGoalCompletionResult

    /**
     * First time reaching daily goal today, and an away dog was restored (all rural dogs are already unlocked).
     */
    data class ReturnOnly(val returnedDog: Dog) : DailyGoalCompletionResult

    /**
     * Daily goal reached, but all rural dogs in DogCatalog have already been unlocked and no dogs were away.
     */
    data object AllDogsUnlocked : DailyGoalCompletionResult
}

class CompleteDailyGoalUseCase(
    private val userProfileRepository: UserProfileRepository,
    private val waterRecordRepository: WaterRecordRepository,
    private val dogRepository: DogRepository
) {
    suspend operator fun invoke(date: LocalDate = LocalDate.now()): DailyGoalCompletionResult {
        val profile = userProfileRepository.getUserProfile()
        val dateStr = date.toString()

        // 1. Crash/kill recovery: If there is an existing pending encounter not yet adopted, restore it
        val pendingDogId = profile.pendingEncounterDogId
        if (!pendingDogId.isNullOrBlank()) {
            val pendingDog = DogCatalog.findDogById(pendingDogId)
            return DailyGoalCompletionResult.PendingEncounter(pendingDog)
        }

        // 2. Calculate hydration summary for the given date
        val records = waterRecordRepository.getRecordsForDateSync(date)
        val summary = HydrationSummary.calculate(profile.dailyGoalMl, records)

        // 3. Goal not reached yet (< 100%) -> Do nothing
        if (!summary.isGoalReached) {
            return DailyGoalCompletionResult.NotReached
        }

        // 4. Goal is reached, but this calendar date was already counted -> Do not trigger another unlock or return
        if (profile.lastCountedGoalDate == dateStr) {
            return DailyGoalCompletionResult.AlreadyCountedToday
        }

        // 5. First time reaching goal today!
        // A. Return one Away Dog (FIFO) if any exist
        val awayDogIds = dogRepository.getAwayDogIdsSync()
        val returnedDog: Dog? = if (awayDogIds.isNotEmpty()) {
            val firstAwayId = awayDogIds.first()
            dogRepository.returnDogFromAway(firstAwayId)
            DogCatalog.findDogById(firstAwayId)
        } else {
            null
        }

        // B. Select next available rural dog for encounter
        val unlockedIds = dogRepository.getUnlockedDogIdsSync()
        val remainingCandidates = DogCatalog.getRemainingUnlockableDogs(unlockedIds)

        return if (remainingCandidates.isEmpty()) {
            // All rural dogs are unlocked
            userProfileRepository.recordGoalCounted(dateStr, pendingDogId = null)
            if (returnedDog != null) {
                DailyGoalCompletionResult.ReturnOnly(returnedDog)
            } else {
                DailyGoalCompletionResult.AllDogsUnlocked
            }
        } else {
            val candidate = remainingCandidates.first()
            userProfileRepository.recordGoalCounted(dateStr, pendingDogId = candidate.id)
            DailyGoalCompletionResult.NewEncounter(dog = candidate, returnedDog = returnedDog)
        }
    }
}
