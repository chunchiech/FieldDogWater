package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.domain.pro.ProAccessProvider

class SelectCompanionDogUseCase(
    private val dogRepository: DogRepository,
    private val proAccessProvider: ProAccessProvider
) {
    suspend operator fun invoke(dogId: String): Boolean {
        val isUnlocked = proAccessProvider.isPro || dogRepository.isDogUnlockedSync(dogId)
        if (!isUnlocked) return false
        if (dogRepository.isDogAwaySync(dogId)) return false

        return dogRepository.selectCompanionDog(dogId)
    }
}
