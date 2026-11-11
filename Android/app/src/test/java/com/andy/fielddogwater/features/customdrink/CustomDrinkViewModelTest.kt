package com.andy.fielddogwater.features.customdrink

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.EvaluateAchievementsUseCase
import com.andy.fielddogwater.domain.usecase.ManageCustomDrinksUseCase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class CustomDrinkViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var db: AppDatabase
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var manageCustomDrinksUseCase: ManageCustomDrinksUseCase
    private val proAccessProvider = SimpleProAccessProvider(initialPro = false)

    @Before
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), Dispatchers.Unconfined)
        val achievementRepository = AchievementRepository(db.userAchievementDao(), Dispatchers.Unconfined)
        val challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), Dispatchers.Unconfined)
        val dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)
        val userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)
        val waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)

        val evaluateAchievementsUseCase = EvaluateAchievementsUseCase(
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            waterRecordRepository = waterRecordRepository,
            isPremiumUserProvider = { proAccessProvider.isPro },
            customDrinksCountProvider = { customDrinkRepository.getAllCustomDrinksSync().size },
            ioDispatcher = Dispatchers.Unconfined
        )

        manageCustomDrinksUseCase = ManageCustomDrinksUseCase(
            customDrinkRepository = customDrinkRepository,
            evaluateAchievementsUseCase = evaluateAchievementsUseCase,
            isPremiumUserProvider = { proAccessProvider.isPro },
            ioDispatcher = Dispatchers.Unconfined
        )
    }

    @After
    fun tearDown() {
        Dispatchers.resetMain()
        db.close()
    }

    @Test
    fun testNonProUserTriggerPaywallOnAdd() = runBlocking {
        proAccessProvider.setPro(false)
        val viewModel = CustomDrinkViewModel(manageCustomDrinksUseCase, proAccessProvider)
        testDispatcher.scheduler.advanceUntilIdle()

        viewModel.addCustomDrink(name = "綠茶")
        testDispatcher.scheduler.advanceUntilIdle()

        val state = viewModel.uiState.value
        assertTrue(state.showPaywall)
        assertEquals(0, state.customDrinks.size)
    }

    @Test
    fun testProUserAddsCustomDrinkSuccessfully() = runBlocking {
        proAccessProvider.setPro(true)
        val viewModel = CustomDrinkViewModel(manageCustomDrinksUseCase, proAccessProvider)
        testDispatcher.scheduler.advanceUntilIdle()

        var successCalled = false
        viewModel.addCustomDrink(
            name = "伯爵鮮奶茶",
            icon = "cup.and.saucer.fill",
            category = "茶飲",
            hydrationFactor = 0.90,
            onSuccess = { successCalled = true }
        )
        testDispatcher.scheduler.advanceUntilIdle()

        assertTrue(successCalled)
        val state = viewModel.uiState.value
        assertFalse(state.showPaywall)
        assertEquals(1, state.customDrinks.size)
        assertEquals("伯爵鮮奶茶", state.customDrinks[0].name)
    }

    @Test
    fun testDeleteCustomDrinkUpdatesUiState() = runBlocking {
        proAccessProvider.setPro(true)
        val viewModel = CustomDrinkViewModel(manageCustomDrinksUseCase, proAccessProvider)
        testDispatcher.scheduler.advanceUntilIdle()

        viewModel.addCustomDrink(name = "自訂飲品A")
        testDispatcher.scheduler.advanceUntilIdle()
        assertEquals(1, viewModel.uiState.value.customDrinks.size)

        val id = viewModel.uiState.value.customDrinks[0].id
        viewModel.deleteCustomDrink(id)
        testDispatcher.scheduler.advanceUntilIdle()

        assertEquals(0, viewModel.uiState.value.customDrinks.size)
    }
}
