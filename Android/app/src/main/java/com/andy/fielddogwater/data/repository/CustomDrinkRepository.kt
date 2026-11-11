package com.andy.fielddogwater.data.repository

import com.andy.fielddogwater.data.local.dao.CustomDrinkDao
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.withContext

class CustomDrinkRepository(
    private val customDrinkDao: CustomDrinkDao,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    val allCustomDrinksFlow: Flow<List<CustomDrinkEntity>> = customDrinkDao.getAllCustomDrinksFlow()

    suspend fun getAllCustomDrinksSync(): List<CustomDrinkEntity> = withContext(ioDispatcher) {
        customDrinkDao.getAllCustomDrinksSync()
    }

    suspend fun getCustomDrinkById(id: String): CustomDrinkEntity? = withContext(ioDispatcher) {
        customDrinkDao.getCustomDrinkById(id)
    }

    suspend fun insertCustomDrink(drink: CustomDrinkEntity) = withContext(ioDispatcher) {
        customDrinkDao.insertCustomDrink(drink)
    }

    suspend fun updateCustomDrink(drink: CustomDrinkEntity) = withContext(ioDispatcher) {
        customDrinkDao.updateCustomDrink(drink)
    }

    suspend fun deleteCustomDrinkById(id: String) = withContext(ioDispatcher) {
        customDrinkDao.deleteCustomDrinkById(id)
    }

    suspend fun clearAll() = withContext(ioDispatcher) {
        customDrinkDao.clearAll()
    }
}
