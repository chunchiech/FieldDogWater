package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.domain.model.Dog
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

class GetSelectedCompanionDogUseCase(
    private val dogRepository: DogRepository
) {
    operator fun invoke(): Flow<Dog> {
        return dogRepository.getSelectedDogIdFlow().map { id ->
            DogCatalog.findDogById(id)
        }
    }
}
