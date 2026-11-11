package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.cooldown.RecordCooldownManager
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId

class AddRetroactiveWaterRecordUseCase(
    private val waterRecordRepository: WaterRecordRepository,
    private val userProfileRepository: UserProfileRepository,
    private val customDrinkRepository: CustomDrinkRepository,
    private val dogRepository: DogRepository,
    private val isPremiumUserProvider: () -> Boolean = { false },
    private val cooldownManager: RecordCooldownManager? = null,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    suspend operator fun invoke(
        amountMl: Double,
        drinkId: String = "water",
        timestamp: Long,
        note: String? = null
    ): Result<WaterRecordEntity> = withContext(ioDispatcher) {
        if (amountMl <= 0.0) {
            return@withContext Result.failure(IllegalArgumentException("Amount must be greater than 0"))
        }

        val zone = ZoneId.systemDefault()
        val startOfToday = LocalDate.now().atStartOfDay(zone).toInstant().toEpochMilli()
        if (timestamp >= startOfToday) {
            return@withContext Result.failure(IllegalArgumentException("Retroactive records must be strictly before today"))
        }

        val isPro = isPremiumUserProvider()
        // Unified Cooldown: All record creation entry points share the 900-second cooldown
        if (cooldownManager != null && !isPro && !cooldownManager.canAddNewRecord(isPro)) {
            return@withContext Result.failure(IllegalStateException("COOLDOWN_ACTIVE"))
        }

        // Resolve drink: custom drink vs catalog drink
        val customDrink = customDrinkRepository.getCustomDrinkById(drinkId)
        val (drinkName, drinkIcon, hydrationFactor) = if (customDrink != null) {
            Triple(customDrink.name, customDrink.icon, customDrink.hydrationCoefficient)
        } else {
            val catalogDrink = DrinkCatalog.allDrinks.firstOrNull { it.id == drinkId }
                ?: DrinkCatalog.defaultWater
            Triple(catalogDrink.name, catalogDrink.iconKey, catalogDrink.hydrationFactor)
        }

        // Insert historical record with complete snapshot
        val savedRecord = waterRecordRepository.insertRecord(
            amountMl = amountMl,
            drinkTypeId = drinkId,
            hydrationFactor = hydrationFactor,
            note = note?.trim()?.ifEmpty { null },
            timestamp = timestamp,
            drinkName = drinkName,
            drinkIcon = drinkIcon
        )

        // Unified Cooldown update: deduct bonus allowance or start 15m cooldown
        cooldownManager?.onRecordAddedSuccessfully(isPro)

        // Evaluate historical date goal completion
        val targetDate = Instant.ofEpochMilli(timestamp).atZone(zone).toLocalDate()
        val dayRecords = waterRecordRepository.getRecordsForDateSync(targetDate)
        val dayEffectiveTotal = dayRecords.sumOf { it.hydrationAmountMl }

        val profile = userProfileRepository.getUserProfile()
        if (dayEffectiveTotal >= profile.dailyGoalMl) {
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

        Result.success(savedRecord)
    }
}
