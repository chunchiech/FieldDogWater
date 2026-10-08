package com.andy.fielddogwater.data.local.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface UnlockedDogDao {
    @Query("SELECT * FROM unlocked_dogs ORDER BY unlockedAt ASC")
    fun getAllUnlockedDogsFlow(): Flow<List<UnlockedDogEntity>>

    @Query("SELECT dogId FROM unlocked_dogs")
    fun getAllUnlockedDogIdsSync(): List<String>

    @Query("SELECT EXISTS(SELECT 1 FROM unlocked_dogs WHERE dogId = :dogId)")
    fun isDogUnlockedSync(dogId: String): Boolean

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    fun unlockDog(entity: UnlockedDogEntity)

    @Query("DELETE FROM unlocked_dogs")
    fun clearAll()
}
