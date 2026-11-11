package com.andy.fielddogwater.data.local.dao

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface CustomDrinkDao {
    @Query("SELECT * FROM custom_drinks ORDER BY createdAt ASC")
    fun getAllCustomDrinksFlow(): Flow<List<CustomDrinkEntity>>

    @Query("SELECT * FROM custom_drinks ORDER BY createdAt ASC")
    fun getAllCustomDrinksSync(): List<CustomDrinkEntity>

    @Query("SELECT * FROM custom_drinks WHERE id = :id LIMIT 1")
    fun getCustomDrinkById(id: String): CustomDrinkEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    fun insertCustomDrink(drink: CustomDrinkEntity)

    @Update
    fun updateCustomDrink(drink: CustomDrinkEntity)

    @Delete
    fun deleteCustomDrink(drink: CustomDrinkEntity)

    @Query("DELETE FROM custom_drinks WHERE id = :id")
    fun deleteCustomDrinkById(id: String)

    @Query("DELETE FROM custom_drinks")
    fun clearAll()
}
