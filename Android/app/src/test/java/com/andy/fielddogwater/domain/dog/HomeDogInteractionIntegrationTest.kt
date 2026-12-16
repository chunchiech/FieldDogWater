package com.andy.fielddogwater.domain.dog

import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.model.DogInteractionManager
import com.andy.fielddogwater.domain.model.DogInteractionState
import com.andy.fielddogwater.domain.usecase.AddWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.AdoptEncounteredDogUseCase
import com.andy.fielddogwater.domain.usecase.CheckFieldAwayUseCase
import com.andy.fielddogwater.domain.usecase.CompleteDailyGoalUseCase
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.GetTodayHydrationSummaryUseCase
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase
import com.andy.fielddogwater.features.home.HomeViewModel
import com.andy.fielddogwater.voice.FakeDogVoiceManager
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class HomeDogInteractionIntegrationTest {

    private val testDispatcher = StandardTestDispatcher()
    private val testScope = TestScope(testDispatcher)
    private lateinit var database: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var fakeVoiceManager: FakeDogVoiceManager
    private lateinit var updateDailyGoalUseCase: UpdateDailyGoalUseCase
    private lateinit var interactionManager: DogInteractionManager

    @Before
    fun setUp() = runBlocking {
        Dispatchers.setMain(testDispatcher)
        database = Room.inMemoryDatabaseBuilder(
            ApplicationProvider.getApplicationContext(),
            AppDatabase::class.java
        ).allowMainThreadQueries().build()

        val dbDispatcher = Dispatchers.Unconfined
        userProfileRepository = UserProfileRepository(database.userProfileDao(), dbDispatcher)
        waterRecordRepository = WaterRecordRepository(database.waterRecordDao(), dbDispatcher)
        dogRepository = DogRepository(database.unlockedDogDao(), database.userProfileDao(), ioDispatcher = dbDispatcher)
        userProfileRepository.getUserProfile()
        fakeVoiceManager = FakeDogVoiceManager()
        updateDailyGoalUseCase = UpdateDailyGoalUseCase(userProfileRepository)
        interactionManager = DogInteractionManager(testScope)
    }

    @After
    fun tearDown() = runBlocking {
        interactionManager.resetForTesting()
        database.close()
        Dispatchers.resetMain()
    }

    private fun createHomeViewModel(): HomeViewModel {
        return HomeViewModel(
            getTodayHydrationSummaryUseCase = GetTodayHydrationSummaryUseCase(
                userProfileRepository,
                waterRecordRepository
            ),
            addWaterRecordUseCase = AddWaterRecordUseCase(waterRecordRepository),
            deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository),
            updateDailyGoalUseCase = updateDailyGoalUseCase,
            completeDailyGoalUseCase = CompleteDailyGoalUseCase(userProfileRepository, waterRecordRepository, dogRepository),
            adoptEncounteredDogUseCase = AdoptEncounteredDogUseCase(dogRepository, userProfileRepository),
            getSelectedCompanionDogUseCase = GetSelectedCompanionDogUseCase(dogRepository),
            checkFieldAwayUseCase = CheckFieldAwayUseCase(userProfileRepository, dogRepository),
            dogVoiceManager = fakeVoiceManager,
            dogInteractionManager = interactionManager
        )
    }

    @Test
    fun `quickAddWater triggers drinking success interaction`() = runTest(testDispatcher) {
        var triggeredState: DogInteractionState? = null
        interactionManager.onInteractionTriggered = { triggeredState = it }

        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        viewModel.quickAddWater(250.0, "water", 1.0)
        advanceUntilIdle()

        assertEquals(DogInteractionState.Drinking, triggeredState)
        job.cancel()
    }

    @Test
    fun `quickAddWater completing daily goal triggers celebration interaction`() = runTest(testDispatcher) {
        var triggeredState: DogInteractionState? = null
        interactionManager.onInteractionTriggered = { triggeredState = it }

        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        // Default goal is 2000ml. Add 2000ml in one quick add to reach goal
        viewModel.quickAddWater(2000.0, "water", 1.0, isQuickAdd = true)
        advanceUntilIdle()

        assertEquals(DogInteractionState.Celebration, triggeredState)
        job.cancel()
    }

    @Test
    fun `hydration reminder triggers greeting alert interaction`() = runTest(testDispatcher) {
        var triggeredState: DogInteractionState? = null
        interactionManager.onInteractionTriggered = { triggeredState = it }

        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        viewModel.onHydrationReminderTriggered()
        advanceUntilIdle()

        assertEquals(DogInteractionState.Greeting, triggeredState)
        job.cancel()
    }
}
