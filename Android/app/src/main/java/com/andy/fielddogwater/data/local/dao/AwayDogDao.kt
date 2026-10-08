package com.andy.fielddogwater.data.local.dao

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface AwayDogDao {
    @Query("SELECT * FROM away_dogs ORDER BY awayAt ASC")
    fun getAllAwayDogsFlow(): Flow<List<AwayDogEntity>>

    @Query("SELECT dogId FROM away_dogs ORDER BY awayAt ASC")
    fun getAllAwayDogIdsSync(): List<String>

    @Query("SELECT EXISTS(SELECT 1 FROM away_dogs WHERE dogId = :dogId)")
    fun isDogAwaySync(dogId: String): Boolean

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun insertAwayDog(entity: AwayDogEntity)

    @Query("DELETE FROM away_dogs WHERE dogId = :dogId")
    fun removeAwayDog(dogId: String)

    @Query("DELETE FROM away_dogs")
    fun clearAll()
}
