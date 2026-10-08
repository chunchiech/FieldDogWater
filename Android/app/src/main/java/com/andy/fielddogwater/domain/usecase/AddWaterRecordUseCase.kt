package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.WaterRecordRepository

class AddWaterRecordUseCase(private val repository: WaterRecordRepository) {
    suspend operator fun invoke(
        amountMl: Double,
        drinkTypeId: String = "water",
        hydrationFactor: Double = 1.0,
        note: String? = null,
        timestamp: Long = System.currentTimeMillis()
    ): WaterRecordEntity {
        return repository.insertRecord(
            amountMl = amountMl,
            drinkTypeId = drinkTypeId,
            hydrationFactor = hydrationFactor,
            note = note,
            timestamp = timestamp
        )
    }
}
