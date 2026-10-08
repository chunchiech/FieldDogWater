package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.repository.WaterRecordRepository

class DeleteWaterRecordUseCase(private val repository: WaterRecordRepository) {
    suspend operator fun invoke(id: String) {
        repository.deleteRecordById(id)
    }
}
