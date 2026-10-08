package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.DogRepository

class UnlockDogUseCase(
    private val dogRepository: DogRepository
) {
    suspend operator fun invoke(dogId: String): Boolean {
        // Corgi is special, cannot be unlocked via general unlock
        if (dogId == DogCatalog.corgiMiniatureDog.id) return false
        return dogRepository.unlockDog(dogId)
    }
}
