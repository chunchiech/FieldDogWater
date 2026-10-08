package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.repository.UserProfileRepository

class CompleteOnboardingUseCase(private val repository: UserProfileRepository) {
    suspend operator fun invoke(weightKg: Double, activityLevel: String, dailyGoalMl: Double) {
        repository.completeOnboarding(weightKg, activityLevel, dailyGoalMl)
    }
}
