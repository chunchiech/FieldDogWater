package com.andy.fielddogwater.domain.model

import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import kotlin.math.roundToInt

data class HydrationSummary(
    val dailyGoalMl: Double = 2000.0,
    val totalIntakeMl: Double = 0.0,
    val effectiveHydrationMl: Double = 0.0,
    val progress: Float = 0.0f,
    val percentageInt: Int = 0,
    val isGoalReached: Boolean = false,
    val remainingMl: Double = 2000.0
) {
    companion object {
        fun calculate(dailyGoalMl: Double, records: List<WaterRecordEntity>): HydrationSummary {
            val totalIntake = records.sumOf { it.amountMl }
            val effectiveHydration = records.sumOf { it.hydrationAmountMl }
            val goal = if (dailyGoalMl <= 0.0) 2000.0 else dailyGoalMl
            val progress = (effectiveHydration / goal).toFloat()
            val percentageInt = kotlin.math.round((effectiveHydration / goal) * 100.0).toInt()
            val isGoalReached = effectiveHydration >= goal
            val remaining = (goal - effectiveHydration).coerceAtLeast(0.0)

            return HydrationSummary(
                dailyGoalMl = goal,
                totalIntakeMl = totalIntake,
                effectiveHydrationMl = effectiveHydration,
                progress = progress,
                percentageInt = percentageInt,
                isGoalReached = isGoalReached,
                remainingMl = remaining
            )
        }
    }
}
