package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.model.HydrationSummary
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine

class GetTodayHydrationSummaryUseCase(
    private val profileRepository: UserProfileRepository,
    private val waterRecordRepository: WaterRecordRepository
) {
    operator fun invoke(): Flow<HydrationSummary> {
        return combine(
            profileRepository.getUserProfileFlow(),
            waterRecordRepository.getTodayRecords()
        ) { profile, todayRecords ->
            val goal = profile?.dailyGoalMl ?: 2000.0
            HydrationSummary.calculate(goal, todayRecords)
        }
    }
}
