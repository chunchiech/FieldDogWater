package com.andy.fielddogwater.data.local.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import com.andy.fielddogwater.data.local.entity.UserAchievementEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface UserAchievementDao {
    @Query("SELECT * FROM user_achievements ORDER BY unlockedAt ASC")
    fun getAllAchievementsFlow(): Flow<List<UserAchievementEntity>>

    @Query("SELECT * FROM user_achievements ORDER BY unlockedAt ASC")
    fun getAllAchievementsSync(): List<UserAchievementEntity>

    @Query("SELECT achievementId FROM user_achievements")
    fun getAllAchievementIdsSync(): List<String>

    @Query("SELECT COUNT(*) > 0 FROM user_achievements WHERE achievementId = :achievementId")
    fun isAchievementUnlockedSync(achievementId: String): Boolean

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    fun unlockAchievement(achievement: UserAchievementEntity)

    @Query("DELETE FROM user_achievements")
    fun clearAll()
}
