package com.andy.fielddogwater.data.local.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import com.andy.fielddogwater.data.local.entity.UserChallengeProgressEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface UserChallengeProgressDao {
    @Query("SELECT * FROM user_challenge_progress ORDER BY startDate ASC")
    fun getAllChallengeProgressFlow(): Flow<List<UserChallengeProgressEntity>>

    @Query("SELECT * FROM user_challenge_progress ORDER BY startDate ASC")
    fun getAllChallengeProgressSync(): List<UserChallengeProgressEntity>

    @Query("SELECT * FROM user_challenge_progress WHERE challengeId = :challengeId LIMIT 1")
    fun getProgressByChallengeIdSync(challengeId: String): UserChallengeProgressEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun upsertProgress(progress: UserChallengeProgressEntity)

    @Update
    fun updateProgress(progress: UserChallengeProgressEntity)

    @Query("DELETE FROM user_challenge_progress")
    fun clearAll()
}
