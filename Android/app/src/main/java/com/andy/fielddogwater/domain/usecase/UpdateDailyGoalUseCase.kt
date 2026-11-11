package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.repository.UserProfileRepository

class UpdateDailyGoalUseCase(private val repository: UserProfileRepository) {
    suspend operator fun invoke(dailyGoalMl: Double) {
        val clamped = dailyGoalMl.coerceIn(500.0, 5000.0)
        repository.updateDailyGoal(clamped)
    }
}
