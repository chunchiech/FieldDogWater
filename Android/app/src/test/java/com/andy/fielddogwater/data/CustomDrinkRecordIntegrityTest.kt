package com.andy.fielddogwater.data

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class CustomDrinkRecordIntegrityTest {

    private lateinit var db: AppDatabase
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var waterRecordRepository: WaterRecordRepository

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), Dispatchers.Unconfined)
        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)
    }

    @After
    fun tearDown() {
        db.close()
    }

    @Test
    fun testDeletingCustomDrinkPreservesHistoricalWaterRecords() = runBlocking {
        // 1. Create custom drink
        val custom = CustomDrinkEntity(
            id = "custom_oolong_tea",
            name = "阿里山高山茶",
            icon = "leaf.fill",
            category = "茶飲",
            hydrationCoefficient = 0.95
        )
        customDrinkRepository.insertCustomDrink(custom)
        assertEquals(1, customDrinkRepository.getAllCustomDrinksSync().size)

        // 2. Log water record using this custom drink
        val record = WaterRecordEntity(
            id = "rec_custom_1",
            amountMl = 500.0,
            hydrationAmountMl = 500.0 * custom.hydrationCoefficient,
            drinkTypeId = custom.id,
            drinkName = custom.name,
            drinkIcon = custom.icon,
            hydrationFactor = custom.hydrationCoefficient,
            note = "Afternoon tea"
        )
        db.waterRecordDao().insertRecord(record)

        // 3. Delete the custom drink from custom_drinks table
        customDrinkRepository.deleteCustomDrinkById(custom.id)
        assertNull(customDrinkRepository.getCustomDrinkById(custom.id))
        assertEquals(0, customDrinkRepository.getAllCustomDrinksSync().size)

        // 4. Verify historical water record remains intact and retains original drinkName and hydration calculation
        val allRecords = waterRecordRepository.getAllRecordsSync()
        assertEquals(1, allRecords.size)
        val preserved = allRecords[0]
        assertEquals("rec_custom_1", preserved.id)
        assertEquals("阿里山高山茶", preserved.drinkName)
        assertEquals("leaf.fill", preserved.drinkIcon)
        assertEquals(475.0, preserved.hydrationAmountMl, 0.001)
        assertEquals("Afternoon tea", preserved.note)
    }
}
