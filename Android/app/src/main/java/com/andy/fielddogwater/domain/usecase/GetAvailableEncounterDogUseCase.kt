package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.domain.model.Dog

class GetAvailableEncounterDogUseCase(
    private val dogRepository: DogRepository
) {
    suspend operator fun invoke(): Dog? {
        val unlockedIds = dogRepository.getUnlockedDogIdsSync()
        // Only look through the 105 general rural dogs pool. Corgi is not in general unlock pool.
        return DogCatalog.ruralDogs.firstOrNull { dog ->
            !unlockedIds.contains(dog.id)
        }
    }
}
