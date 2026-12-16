package com.andy.fielddogwater.voice

import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.usecase.AddWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.AdoptEncounteredDogUseCase
import com.andy.fielddogwater.domain.usecase.CheckFieldAwayUseCase
import com.andy.fielddogwater.domain.usecase.CompleteDailyGoalUseCase
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.GetTodayHydrationSummaryUseCase
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase
import com.andy.fielddogwater.features.home.HomeViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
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
class HomeVoiceInteractionIntegrationTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var database: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var fakeVoiceManager: FakeDogVoiceManager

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
    }

    @After
    fun tearDown() = runBlocking {
        com.andy.fielddogwater.domain.model.DogInteractionManager.getInstance().resetForTesting()
        Dispatchers.resetMain()
        database.close()
    }

    private fun createHomeViewModel(): HomeViewModel {
        return HomeViewModel(
            getTodayHydrationSummaryUseCase = GetTodayHydrationSummaryUseCase(
                userProfileRepository,
                waterRecordRepository
            ),
            addWaterRecordUseCase = AddWaterRecordUseCase(waterRecordRepository),
            deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository),
            updateDailyGoalUseCase = UpdateDailyGoalUseCase(userProfileRepository),
            completeDailyGoalUseCase = CompleteDailyGoalUseCase(userProfileRepository, waterRecordRepository, dogRepository),
            adoptEncounteredDogUseCase = AdoptEncounteredDogUseCase(dogRepository, userProfileRepository),
            getSelectedCompanionDogUseCase = GetSelectedCompanionDogUseCase(dogRepository),
            checkFieldAwayUseCase = CheckFieldAwayUseCase(userProfileRepository, dogRepository),
            dogVoiceManager = fakeVoiceManager
        )
    }

    @Test
    fun testOnDogTapped_TriggersDogTapVoiceEvent() = runTest(testDispatcher) {
        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        viewModel.onDogTapped()

        assertEquals(1, fakeVoiceManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.DOG_TAP, fakeVoiceManager.spokenEvents[0])
        job.cancel()
    }

    @Test
    fun testQuickAddWater_WhenGoalNotReached_TriggersQuickAddSuccessOnly() = runTest(testDispatcher) {
        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        // Goal is default 2000ml, adding 250ml
        viewModel.quickAddWater(250.0, "water", 1.0, isQuickAdd = true)
        advanceUntilIdle()

        assertEquals(1, fakeVoiceManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.QUICK_ADD_SUCCESS, fakeVoiceManager.spokenEvents[0])
        job.cancel()
    }

    @Test
    fun testCustomAddWater_WhenGoalNotReached_TriggersWaterRecordedOnly() = runTest(testDispatcher) {
        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        // Not a quick add (e.g. from Custom Sheet)
        viewModel.quickAddWater(300.0, "tea", 1.0, isQuickAdd = false)
        advanceUntilIdle()

        assertEquals(1, fakeVoiceManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.WATER_RECORDED, fakeVoiceManager.spokenEvents[0])
        job.cancel()
    }

    @Test
    fun testGoalCompleted_TakesPrecedenceOverQuickAddAndWaterRecorded() = runTest(testDispatcher) {
        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        fakeVoiceManager.spokenEvents.clear()

        // Default goal is 2000ml. Add 2000ml in one quick add to reach goal
        viewModel.quickAddWater(2000.0, "water", 1.0, isQuickAdd = true)
        advanceUntilIdle()

        // Strictly ONE event emitted, and it MUST be WATER_GOAL_COMPLETED
        assertEquals(1, fakeVoiceManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.WATER_GOAL_COMPLETED, fakeVoiceManager.spokenEvents[0])
        job.cancel()
    }

    @Test
    fun testRemindersAndEncouragementVoiceTriggers() = runTest(testDispatcher) {
        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        viewModel.onHydrationReminderTriggered()
        assertEquals(1, fakeVoiceManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.WATER_REMINDER, fakeVoiceManager.spokenEvents[0])

        viewModel.playEncouragement()
        assertEquals(2, fakeVoiceManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.ENCOURAGEMENT, fakeVoiceManager.spokenEvents[1])
        job.cancel()
    }

    @Test
    fun testAdoptEncounteredDog_TriggersDogUnlockedVoice() = runTest(testDispatcher) {
        val viewModel = createHomeViewModel()
        val job = launch { viewModel.summaryState.collect() }
        advanceUntilIdle()

        val dog = com.andy.fielddogwater.catalog.DogCatalog.allDogs.first { it.id == "dog_yellow" }
        viewModel.adoptEncounteredDog(dog)
        advanceUntilIdle()

        assertEquals(1, fakeVoiceManager.spokenEvents.size)
        assertEquals(DogVoiceEvent.DOG_UNLOCKED, fakeVoiceManager.spokenEvents[0])
        job.cancel()
    }
}
