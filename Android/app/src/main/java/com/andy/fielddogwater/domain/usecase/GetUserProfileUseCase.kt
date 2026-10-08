package com.andy.fielddogwater.domain.usecase

import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.UserProfileRepository
import kotlinx.coroutines.flow.Flow

class GetUserProfileUseCase(private val repository: UserProfileRepository) {
    operator fun invoke(): Flow<UserProfileEntity?> = repository.getUserProfileFlow()

    suspend fun getSync(): UserProfileEntity = repository.getUserProfile()
}
