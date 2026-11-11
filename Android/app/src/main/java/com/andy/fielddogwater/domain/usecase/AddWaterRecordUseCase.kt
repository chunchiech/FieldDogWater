package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.cooldown.RecordCooldownManager
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.ProAccessProvider

class AddWaterRecordUseCase(
    private val repository: WaterRecordRepository,
    private val cooldownManager: RecordCooldownManager? = null,
    private val proAccessProvider: ProAccessProvider? = null,
    private val isPremiumUserProvider: () -> Boolean = { proAccessProvider?.isPro ?: false }
) {
    suspend operator fun invoke(
        amountMl: Double,
        drinkTypeId: String = "water",
        hydrationFactor: Double = 1.0,
        note: String? = null,
        timestamp: Long = System.currentTimeMillis()
    ): WaterRecordEntity {
        val isPro = isPremiumUserProvider()
        if (cooldownManager != null && !isPro && !cooldownManager.canAddNewRecord(isPro)) {
            throw IllegalStateException("COOLDOWN_ACTIVE")
        }

        val record = repository.insertRecord(
            amountMl = amountMl,
            drinkTypeId = drinkTypeId,
            hydrationFactor = hydrationFactor,
            note = note,
            timestamp = timestamp
        )

        cooldownManager?.onRecordAddedSuccessfully(isPro)
        return record
    }
}
