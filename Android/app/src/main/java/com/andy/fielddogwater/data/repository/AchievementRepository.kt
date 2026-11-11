package com.andy.fielddogwater.data.repository

import com.andy.fielddogwater.data.local.dao.UserAchievementDao
import com.andy.fielddogwater.data.local.entity.UserAchievementEntity
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.withContext

class AchievementRepository(
    private val userAchievementDao: UserAchievementDao,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    fun getAllAchievementsFlow(): Flow<List<UserAchievementEntity>> {
        return userAchievementDao.getAllAchievementsFlow()
    }

    suspend fun getAllUnlockedAchievementIds(): List<String> = withContext(ioDispatcher) {
        userAchievementDao.getAllAchievementIdsSync()
    }

    suspend fun isAchievementUnlocked(achievementId: String): Boolean = withContext(ioDispatcher) {
        userAchievementDao.isAchievementUnlockedSync(achievementId)
    }

    suspend fun unlockAchievement(achievementId: String, unlockedAt: Long = System.currentTimeMillis()): Boolean = withContext(ioDispatcher) {
        if (userAchievementDao.isAchievementUnlockedSync(achievementId)) {
            false
        } else {
            userAchievementDao.unlockAchievement(
                UserAchievementEntity(
                    id = achievementId,
                    achievementId = achievementId,
                    unlockedAt = unlockedAt
                )
            )
            true
        }
    }

    suspend fun clearAll() = withContext(ioDispatcher) {
        userAchievementDao.clearAll()
    }
}
