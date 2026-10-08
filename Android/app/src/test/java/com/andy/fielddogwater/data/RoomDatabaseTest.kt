package com.andy.fielddogwater.data

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.dao.UserProfileDao
import com.andy.fielddogwater.data.local.dao.WaterRecordDao
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class RoomDatabaseTest {

    private lateinit var database: AppDatabase
    private lateinit var userProfileDao: UserProfileDao
    private lateinit var waterRecordDao: WaterRecordDao
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository

    @Before
    fun setup() {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        userProfileDao = database.userProfileDao()
        waterRecordDao = database.waterRecordDao()
        userProfileRepository = UserProfileRepository(userProfileDao)
        waterRecordRepository = WaterRecordRepository(waterRecordDao)
    }

    @After
    fun tearDown() {
        database.close()
    }

    @Test
    fun testUserProfileDefaultsAndSave() = runBlocking {
        val defaultProfile = userProfileRepository.getUserProfile()
        assertNotNull(defaultProfile)
        assertEquals(2000.0, defaultProfile.dailyGoalMl, 0.001)

        userProfileRepository.completeOnboarding(
            weightKg = 70.0,
            activityLevel = "veryActive",
            dailyGoalMl = 2800.0
        )

        val updated = userProfileRepository.getUserProfileFlow().first()
        assertNotNull(updated)
        assertEquals(70.0, updated!!.weightKg, 0.001)
        assertEquals("veryActive", updated.activityLevel)
        assertEquals(2800.0, updated.dailyGoalMl, 0.001)
        assertTrue(updated.onboardingCompleted)
    }

    @Test
    fun testWaterRecordInsertQueryAndDelete() = runBlocking {
        val inserted = waterRecordRepository.insertRecord(
            amountMl = 350.0,
            drinkTypeId = "tea",
            hydrationFactor = 0.95
        )

        assertEquals(350.0, inserted.amountMl, 0.001)
        assertEquals(332.5, inserted.hydrationAmountMl, 0.001)

        val allRecords = waterRecordRepository.allRecords.first()
        assertEquals(1, allRecords.size)
        assertEquals("tea", allRecords[0].drinkTypeId)

        val todayRecords = waterRecordRepository.getTodayRecords().first()
        assertEquals(1, todayRecords.size)

        waterRecordRepository.deleteRecordById(inserted.id)
        val afterDelete = waterRecordRepository.allRecords.first()
        assertEquals(0, afterDelete.size)
    }
}
