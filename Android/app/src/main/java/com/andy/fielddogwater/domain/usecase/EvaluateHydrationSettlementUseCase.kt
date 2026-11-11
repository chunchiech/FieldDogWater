package com.andy.fielddogwater.domain.usecase

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

data class HydrationSettlementResult(
    val goalResult: DailyGoalCompletionResult,
    val newlyUnlockedAchievements: List<UnlockedAchievementReward>,
    val newlyCompletedChallenges: List<CompletedChallengeReward>
)

class EvaluateHydrationSettlementUseCase(
    private val completeDailyGoalUseCase: CompleteDailyGoalUseCase,
    private val evaluateAchievementsUseCase: EvaluateAchievementsUseCase,
    private val evaluateChallengesUseCase: EvaluateChallengesUseCase
) {
    suspend operator fun invoke(): HydrationSettlementResult = withContext(Dispatchers.IO) {
        // 1. Evaluate goal completion and dog encounters/returns
        val goalResult = completeDailyGoalUseCase()

        // 2. Evaluate challenges progress and unlocks
        val completedChallenges = evaluateChallengesUseCase()

        // 3. Evaluate achievements and dog rewards
        val unlockedAchievements = evaluateAchievementsUseCase()

        HydrationSettlementResult(
            goalResult = goalResult,
            newlyUnlockedAchievements = unlockedAchievements,
            newlyCompletedChallenges = completedChallenges
        )
    }
}
