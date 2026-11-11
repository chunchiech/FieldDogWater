package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.withContext
import java.util.UUID

class ManageCustomDrinksUseCase(
    private val customDrinkRepository: CustomDrinkRepository,
    private val evaluateAchievementsUseCase: EvaluateAchievementsUseCase? = null,
    private val isPremiumUserProvider: () -> Boolean = { false },
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    val allCustomDrinksFlow: Flow<List<CustomDrinkEntity>> = customDrinkRepository.allCustomDrinksFlow

    suspend fun getAllCustomDrinks(): List<CustomDrinkEntity> = withContext(ioDispatcher) {
        customDrinkRepository.getAllCustomDrinksSync()
    }

    suspend fun addCustomDrink(
        name: String,
        icon: String = "cup.and.saucer.fill",
        category: String = "Custom",
        hydrationFactor: Double = 1.0
    ): Result<CustomDrinkEntity> = withContext(ioDispatcher) {
        val trimmedName = name.trim()
        if (trimmedName.isEmpty()) {
            return@withContext Result.failure(IllegalArgumentException("Name cannot be empty"))
        }

        if (!isPremiumUserProvider()) {
            return@withContext Result.failure(IllegalStateException("PRO_REQUIRED"))
        }

        val clampedFactor = hydrationFactor.coerceIn(0.50, 1.0)
        val entity = CustomDrinkEntity(
            id = UUID.randomUUID().toString(),
            name = trimmedName,
            icon = icon,
            category = category,
            hydrationCoefficient = clampedFactor,
            createdAt = System.currentTimeMillis()
        )

        customDrinkRepository.insertCustomDrink(entity)
        evaluateAchievementsUseCase?.invoke()

        Result.success(entity)
    }

    suspend fun updateCustomDrink(
        id: String,
        name: String,
        icon: String,
        category: String,
        hydrationFactor: Double
    ): Result<CustomDrinkEntity> = withContext(ioDispatcher) {
        val trimmedName = name.trim()
        if (trimmedName.isEmpty()) {
            return@withContext Result.failure(IllegalArgumentException("Name cannot be empty"))
        }

        val existing = customDrinkRepository.getCustomDrinkById(id)
            ?: return@withContext Result.failure(NoSuchElementException("Custom drink not found"))

        val clampedFactor = hydrationFactor.coerceIn(0.50, 1.0)
        val updated = existing.copy(
            name = trimmedName,
            icon = icon,
            category = category,
            hydrationCoefficient = clampedFactor
        )

        customDrinkRepository.updateCustomDrink(updated)
        Result.success(updated)
    }

    suspend fun deleteCustomDrink(id: String): Result<Unit> = withContext(ioDispatcher) {
        customDrinkRepository.deleteCustomDrinkById(id)
        Result.success(Unit)
    }
}
