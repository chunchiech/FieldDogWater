package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.domain.model.DogUnlockStatus
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine

class GetDogCollectionUseCase(
    private val dogRepository: DogRepository,
    private val proAccessProvider: ProAccessProvider
) {
    operator fun invoke(): Flow<List<DogUnlockStatus>> {
        return combine(
            dogRepository.getUnlockedDogIdsFlow(),
            dogRepository.getSelectedDogIdFlow(),
            dogRepository.getAwayDogIdsFlow(),
            proAccessProvider.isProFlow
        ) { unlockedIds, selectedId, awayIds, isPro ->
            DogCatalog.allDogs.map { dog ->
                val isUnlocked = when {
                    dog.isSpecialCollection -> true // Special Corgi is always available
                    isPro -> true                  // PRO unlocks all 105 general dogs
                    else -> unlockedIds.contains(dog.id) || dog.unlockedByDefault
                }
                // Special Corgi is never away; an unlocked dog in awayIds is away in the field
                val isAway = if (dog.isSpecialCollection) false else (isUnlocked && awayIds.contains(dog.id))
                DogUnlockStatus(
                    dog = dog,
                    isUnlocked = isUnlocked,
                    isAway = isAway,
                    isCurrentCompanion = (dog.id == selectedId)
                )
            }
        }
    }
}
