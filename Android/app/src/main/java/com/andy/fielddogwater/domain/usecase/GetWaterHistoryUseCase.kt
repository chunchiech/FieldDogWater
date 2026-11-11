package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.onStart

class GetWaterHistoryUseCase(private val repository: WaterRecordRepository) {
    operator fun invoke(): Flow<List<WaterRecordEntity>> = repository.allRecords
        .onStart { emit(repository.getAllRecordsSync()) }
}
