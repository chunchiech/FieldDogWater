package com.andy.fielddogwater.data.local.dao

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface WaterRecordDao {
    @Query("SELECT * FROM water_records ORDER BY timestamp DESC")
    fun getAllRecords(): Flow<List<WaterRecordEntity>>

    @Query("SELECT * FROM water_records WHERE timestamp >= :startTime AND timestamp < :endTime ORDER BY timestamp DESC")
    fun getRecordsBetween(startTime: Long, endTime: Long): Flow<List<WaterRecordEntity>>

    @Query("SELECT * FROM water_records WHERE timestamp >= :startTime AND timestamp < :endTime ORDER BY timestamp DESC")
    fun getRecordsBetweenSync(startTime: Long, endTime: Long): List<WaterRecordEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun insertRecord(record: WaterRecordEntity)

    @Update
    fun updateRecord(record: WaterRecordEntity)

    @Delete
    fun deleteRecord(record: WaterRecordEntity)

    @Query("DELETE FROM water_records WHERE id = :id")
    fun deleteRecordById(id: String)

    @Query("DELETE FROM water_records")
    fun clearAll()
}
