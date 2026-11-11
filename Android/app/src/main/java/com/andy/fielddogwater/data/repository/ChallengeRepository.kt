package com.andy.fielddogwater.data.repository

import com.andy.fielddogwater.data.local.dao.UserChallengeProgressDao
import com.andy.fielddogwater.data.local.entity.UserChallengeProgressEntity
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.withContext

class ChallengeRepository(
    private val userChallengeProgressDao: UserChallengeProgressDao,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    fun getAllChallengeProgressFlow(): Flow<List<UserChallengeProgressEntity>> {
        return userChallengeProgressDao.getAllChallengeProgressFlow()
    }

    suspend fun getAllChallengeProgress(): List<UserChallengeProgressEntity> = withContext(ioDispatcher) {
        userChallengeProgressDao.getAllChallengeProgressSync()
    }

    suspend fun getProgress(challengeId: String): UserChallengeProgressEntity? = withContext(ioDispatcher) {
        userChallengeProgressDao.getProgressByChallengeIdSync(challengeId)
    }

    suspend fun upsertProgress(
        challengeId: String,
        currentDay: Int,
        isCompleted: Boolean,
        startDate: Long = System.currentTimeMillis(),
        completedDate: Long? = null
    ): Unit = withContext(ioDispatcher) {
        val existing = userChallengeProgressDao.getProgressByChallengeIdSync(challengeId)
        val progressEntity = UserChallengeProgressEntity(
            id = existing?.id ?: challengeId,
            challengeId = challengeId,
            startDate = existing?.startDate ?: startDate,
            currentDay = currentDay,
            isCompleted = isCompleted,
            completedDate = if (isCompleted) (completedDate ?: System.currentTimeMillis()) else existing?.completedDate
        )
        userChallengeProgressDao.upsertProgress(progressEntity)
    }

    suspend fun clearAll() = withContext(ioDispatcher) {
        userChallengeProgressDao.clearAll()
    }
}
