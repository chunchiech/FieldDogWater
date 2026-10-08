package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class UseCasesTest {

    private lateinit var database: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var getTodayHydrationSummaryUseCase: GetTodayHydrationSummaryUseCase
    private lateinit var addWaterRecordUseCase: AddWaterRecordUseCase
    private lateinit var completeOnboardingUseCase: CompleteOnboardingUseCase

    @Before
    fun setup() = runBlocking {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        userProfileRepository = UserProfileRepository(database.userProfileDao())
        waterRecordRepository = WaterRecordRepository(database.waterRecordDao())

        // Ensure default profile exists
        userProfileRepository.getUserProfile()

        getTodayHydrationSummaryUseCase = GetTodayHydrationSummaryUseCase(
            userProfileRepository,
            waterRecordRepository
        )
        addWaterRecordUseCase = AddWaterRecordUseCase(waterRecordRepository)
        completeOnboardingUseCase = CompleteOnboardingUseCase(userProfileRepository)
    }

    @After
    fun tearDown() = runBlocking {
        database.close()
    }

    @Test
    fun testCompleteOnboardingUpdatesGoal() = runBlocking {
        completeOnboardingUseCase(weightKg = 60.0, activityLevel = "moderate", dailyGoalMl = 2100.0)
        val profile = userProfileRepository.getUserProfileFlow().first()
        assertTrue(profile!!.onboardingCompleted)
        assertEquals(2100.0, profile.dailyGoalMl, 0.001)

        val summary = getTodayHydrationSummaryUseCase().first()
        assertEquals(2100.0, summary.dailyGoalMl, 0.001)
        assertFalse(summary.isGoalReached)
    }

    @Test
    fun testAddWaterRecordReachesGoal() = runBlocking {
        userProfileRepository.updateDailyGoal(1000.0)

        addWaterRecordUseCase(amountMl = 500.0, drinkTypeId = "water", hydrationFactor = 1.0)
        var summary = getTodayHydrationSummaryUseCase().first()
        assertEquals(500.0, summary.effectiveHydrationMl, 0.001)
        assertEquals(50, summary.percentageInt)
        assertFalse(summary.isGoalReached)

        // Add coffee (300ml * 0.85 = 255ml)
        addWaterRecordUseCase(amountMl = 300.0, drinkTypeId = "coffee", hydrationFactor = 0.85)
        summary = getTodayHydrationSummaryUseCase().first()
        assertEquals(755.0, summary.effectiveHydrationMl, 0.001)
        assertFalse(summary.isGoalReached)

        // Add water (300ml * 1.0 = 300ml) -> total = 1055ml >= 1000ml -> Goal Reached!
        addWaterRecordUseCase(amountMl = 300.0, drinkTypeId = "water", hydrationFactor = 1.0)
        summary = getTodayHydrationSummaryUseCase().first()
        assertEquals(1055.0, summary.effectiveHydrationMl, 0.001)
        assertTrue(summary.isGoalReached)
        assertEquals(106, summary.percentageInt)
    }
}
