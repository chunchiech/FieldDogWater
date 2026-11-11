package com.andy.fielddogwater.data.repository

import com.andy.fielddogwater.data.local.dao.WaterRecordDao
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.withContext
import java.util.Calendar

/**
 * Every blocking Room call is dispatched to [ioDispatcher] (default [Dispatchers.IO])
 * so that no database access can ever run on the main thread. Room throws
 * IllegalStateException("Cannot access database on the main thread") otherwise.
 *
 * The dispatcher is injectable so tests can supply a deterministic one.
 */
class WaterRecordRepository(
    private val waterRecordDao: WaterRecordDao,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {
    val allRecords: Flow<List<WaterRecordEntity>> = waterRecordDao.getAllRecords()

    fun getTodayRecords(): Flow<List<WaterRecordEntity>> {
        val cal = Calendar.getInstance()
        cal.set(Calendar.HOUR_OF_DAY, 0)
        cal.set(Calendar.MINUTE, 0)
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        val startOfDay = cal.timeInMillis

        cal.add(Calendar.DAY_OF_YEAR, 1)
        val endOfDay = cal.timeInMillis

        return waterRecordDao.getRecordsBetween(startOfDay, endOfDay)
    }

    suspend fun getRecordsForDateSync(date: java.time.LocalDate): List<WaterRecordEntity> =
        withContext(ioDispatcher) {
            val zoneId = java.time.ZoneId.systemDefault()
            val startOfDay = date.atStartOfDay(zoneId).toInstant().toEpochMilli()
            val endOfDay = date.plusDays(1).atStartOfDay(zoneId).toInstant().toEpochMilli()
            waterRecordDao.getRecordsBetweenSync(startOfDay, endOfDay)
        }

    suspend fun getTodayRecordsSync(): List<WaterRecordEntity> =
        getRecordsForDateSync(java.time.LocalDate.now())

    suspend fun getAllRecordsSync(): List<WaterRecordEntity> = withContext(ioDispatcher) {
        waterRecordDao.getRecordsBetweenSync(0L, Long.MAX_VALUE)
    }

    suspend fun insertRecord(
        amountMl: Double,
        drinkTypeId: String = "water",
        hydrationFactor: Double = 1.0,
        note: String? = null,
        timestamp: Long = System.currentTimeMillis(),
        drinkName: String? = null,
        drinkIcon: String? = null
    ): WaterRecordEntity = withContext(ioDispatcher) {
        val effectiveHydration = amountMl * hydrationFactor
        val entity = WaterRecordEntity(
            amountMl = amountMl,
            drinkTypeId = drinkTypeId,
            hydrationAmountMl = effectiveHydration,
            note = note,
            timestamp = timestamp,
            drinkName = drinkName,
            drinkIcon = drinkIcon,
            hydrationFactor = hydrationFactor
        )
        waterRecordDao.insertRecord(entity)
        entity
    }

    suspend fun updateRecord(record: WaterRecordEntity) = withContext(ioDispatcher) {
        waterRecordDao.updateRecord(record)
    }

    suspend fun deleteRecordById(id: String) = withContext(ioDispatcher) {
        waterRecordDao.deleteRecordById(id)
    }

    suspend fun clearAll() = withContext(ioDispatcher) {
        waterRecordDao.clearAll()
    }
}
