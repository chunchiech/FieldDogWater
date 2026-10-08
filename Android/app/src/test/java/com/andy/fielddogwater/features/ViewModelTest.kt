package com.andy.fielddogwater.features

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.usecase.AddWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.AdoptEncounteredDogUseCase
import com.andy.fielddogwater.domain.usecase.CheckFieldAwayUseCase
import com.andy.fielddogwater.domain.usecase.CompleteDailyGoalUseCase
import com.andy.fielddogwater.domain.usecase.CompleteOnboardingUseCase
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.GetTodayHydrationSummaryUseCase
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase
import com.andy.fielddogwater.features.home.HomeViewModel
import com.andy.fielddogwater.features.onboarding.OnboardingViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class ViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var database: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository

    @Before
    fun setup(): Unit = runBlocking<Unit> {
        Dispatchers.setMain(testDispatcher)
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()
        // Unconfined keeps the repository DB hop inline so runTest stays deterministic.
        val dbDispatcher = Dispatchers.Unconfined
        userProfileRepository = UserProfileRepository(database.userProfileDao(), dbDispatcher)
        waterRecordRepository = WaterRecordRepository(database.waterRecordDao(), dbDispatcher)
        userProfileRepository.getUserProfile()
    }

    @After
    fun tearDown() = runBlocking {
        Dispatchers.resetMain()
        database.close()
    }

    @Test
    fun testOnboardingViewModelStateUpdates() = runTest {
        val viewModel = OnboardingViewModel(CompleteOnboardingUseCase(userProfileRepository))

        viewModel.onWeightChanged(80.0)
        viewModel.onActivityLevelChanged(ActivityLevel.VERY_ACTIVE)
        // 80 * 40 = 3200 ml
        assertEquals(3200.0, viewModel.uiState.value.estimatedGoalMl, 0.001)

        var completed = false
        viewModel.submitOnboarding { completed = true }
        advanceUntilIdle()

        assertTrue(viewModel.uiState.value.isCompleted)
        assertTrue(completed)
        assertTrue(userProfileRepository.getUserProfileFlow().first()!!.onboardingCompleted)
    }

    @Test
    fun testHomeViewModelQuickAdd() = runTest {
        val dogRepository = DogRepository(database.unlockedDogDao(), database.userProfileDao(), ioDispatcher = Dispatchers.Unconfined)
        val completeDailyGoalUseCase = CompleteDailyGoalUseCase(userProfileRepository, waterRecordRepository, dogRepository)
        val adoptEncounteredDogUseCase = AdoptEncounteredDogUseCase(dogRepository, userProfileRepository)
        val getSelectedCompanionDogUseCase = GetSelectedCompanionDogUseCase(dogRepository)
        val checkFieldAwayUseCase = CheckFieldAwayUseCase(userProfileRepository, dogRepository)

        val homeViewModel = HomeViewModel(
            getTodayHydrationSummaryUseCase = GetTodayHydrationSummaryUseCase(
                userProfileRepository,
                waterRecordRepository
            ),
            addWaterRecordUseCase = AddWaterRecordUseCase(waterRecordRepository),
            deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository),
            updateDailyGoalUseCase = UpdateDailyGoalUseCase(userProfileRepository),
            completeDailyGoalUseCase = completeDailyGoalUseCase,
            adoptEncounteredDogUseCase = adoptEncounteredDogUseCase,
            getSelectedCompanionDogUseCase = getSelectedCompanionDogUseCase,
            checkFieldAwayUseCase = checkFieldAwayUseCase
        )

        homeViewModel.quickAddWater(amountMl = 500.0, drinkTypeId = "water", hydrationFactor = 1.0)
        advanceUntilIdle()

        val records = waterRecordRepository.allRecords.first()
        assertEquals(1, records.size)
        assertEquals(500.0, records[0].amountMl, 0.001)
    }
}
