package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.model.Dog

class AdoptEncounteredDogUseCase(
    private val dogRepository: DogRepository,
    private val userProfileRepository: UserProfileRepository
) {
    suspend operator fun invoke(dogId: String? = null): Dog? {
        val profile = userProfileRepository.getUserProfile()
        val targetDogId = dogId ?: profile.pendingEncounterDogId ?: return null

        // Special Corgi cannot be unlocked or adopted via rural encounter pool
        if (targetDogId == DogCatalog.corgiMiniatureDog.id) {
            return null
        }

        val dog = DogCatalog.findDogById(targetDogId)

        // 1. Permanently record unlock in Room database
        dogRepository.unlockDog(targetDogId)

        // 2. Set as current companion dog
        dogRepository.selectCompanionDog(targetDogId)

        // 3. Clear pending encounter state
        userProfileRepository.clearPendingEncounterDog()

        return dog
    }
}
