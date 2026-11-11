package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

class UpdateWaterRecordUseCase(
    private val waterRecordRepository: WaterRecordRepository,
    private val userProfileRepository: UserProfileRepository,
    private val customDrinkRepository: CustomDrinkRepository,
    private val dogRepository: DogRepository,
    private val proAccessProvider: ProAccessProvider
) {
    suspend operator fun invoke(
        recordId: String,
        amountMl: Double,
        drinkId: String,
        timestamp: Long,
        note: String? = null
    ): Result<WaterRecordEntity> {
        if (amountMl <= 0.0) {
            return Result.failure(IllegalArgumentException("Amount must be greater than 0"))
        }

        val zone = ZoneId.systemDefault()
        val nowMs = System.currentTimeMillis()
        if (timestamp > nowMs + 60_000) {
            return Result.failure(IllegalArgumentException("Cannot set record timestamp in the future"))
        }

        val isPro = proAccessProvider.isPro
        val customDrink = customDrinkRepository.getCustomDrinkById(drinkId)
        val catalogDrink = DrinkCatalog.allDrinks.firstOrNull { it.id == drinkId }

        val factor: Double
        val name: String
        val icon: String

        if (customDrink != null) {
            if (!isPro) {
                return Result.failure(IllegalStateException("PRO_REQUIRED"))
            }
            factor = customDrink.hydrationCoefficient
            name = customDrink.name
            icon = customDrink.icon
        } else if (catalogDrink != null) {
            if (catalogDrink.premiumRequired && !isPro) {
                return Result.failure(IllegalStateException("PRO_REQUIRED"))
            }
            factor = catalogDrink.hydrationFactor
            name = catalogDrink.name
            icon = catalogDrink.iconKey
        } else {
            factor = DrinkCatalog.defaultWater.hydrationFactor
            name = DrinkCatalog.defaultWater.name
            icon = DrinkCatalog.defaultWater.iconKey
        }

        val effectiveHydration = amountMl * factor
        val updatedEntity = WaterRecordEntity(
            id = recordId,
            amountMl = amountMl,
            drinkTypeId = drinkId,
            hydrationAmountMl = effectiveHydration,
            note = note?.trim()?.ifBlank { null },
            timestamp = timestamp,
            drinkName = name,
            drinkIcon = icon,
            hydrationFactor = factor
        )

        waterRecordRepository.updateRecord(updatedEntity)

        // Evaluate historical date goal completion
        val targetDate = Instant.ofEpochMilli(timestamp).atZone(zone).toLocalDate()
        val dayRecords = waterRecordRepository.getRecordsForDateSync(targetDate)
        val dayEffectiveTotal = dayRecords.sumOf { it.hydrationAmountMl }

        val profile = userProfileRepository.getUserProfile()
        if (dayEffectiveTotal >= profile.dailyGoalMl && profile.dailyGoalMl > 0) {
            val dateStr = targetDate.toString()
            val alreadyCounted = profile.countedGoalDatesJson.contains("\"$dateStr\"") || profile.lastCountedGoalDate == dateStr
            if (!alreadyCounted) {
                // Restore an away dog if any exists (FIFO)
                val awayDogs = dogRepository.getAwayDogIdsSync()
                if (awayDogs.isNotEmpty()) {
                    dogRepository.returnDogFromAway(awayDogs.first())
                }

                // Check 3-day dog encounter progression
                val newProgress = profile.dogUnlockProgress + 1
                var pendingDogId: String? = null
                if (newProgress >= 3) {
                    val unlocked = dogRepository.getUnlockedDogIdsSync()
                    val candidates = DogCatalog.getRemainingUnlockableDogs(unlocked)
                    if (candidates.isNotEmpty()) {
                        pendingDogId = candidates.first().id
                    }
                }

                userProfileRepository.recordHistoricalGoalCounted(dateStr, pendingDogId)
            }
        }

        return Result.success(updatedEntity)
    }
}
