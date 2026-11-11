package com.andy.fielddogwater.features.achievements

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.AchievementCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.EvaluateAchievementsUseCase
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
class AchievementsViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var db: AppDatabase
    private lateinit var achievementRepository: AchievementRepository
    private lateinit var evaluateUseCase: EvaluateAchievementsUseCase
    private val proAccessProvider = SimpleProAccessProvider(initialPro = false)

    @Before
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        achievementRepository = AchievementRepository(db.userAchievementDao(), Dispatchers.Unconfined)
        val challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), Dispatchers.Unconfined)
        val dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)
        val userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)
        val waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)

        evaluateUseCase = EvaluateAchievementsUseCase(
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            waterRecordRepository = waterRecordRepository,
            isPremiumUserProvider = { proAccessProvider.isPro }
        )
    }

    @After
    fun tearDown() {
        Dispatchers.resetMain()
        db.close()
    }

    @Test
    fun testInitialUiState() = runBlocking {
        val viewModel = AchievementsViewModel(
            achievementRepository = achievementRepository,
            evaluateAchievementsUseCase = evaluateUseCase,
            proAccessProvider = proAccessProvider
        )

        testDispatcher.scheduler.advanceUntilIdle()

        val state = viewModel.uiState.value
        assertEquals(8, state.pastoralAchievements.size)
        assertEquals(12, state.legacyAchievements.size)
        assertEquals(0, state.completedPastoralCount)
        assertEquals(8, state.totalPastoralCount)
        assertFalse(state.isProUnlocked)
    }

    @Test
    fun testUnlockUpdatesUiState() = runBlocking {
        val viewModel = AchievementsViewModel(
            achievementRepository = achievementRepository,
            evaluateAchievementsUseCase = evaluateUseCase,
            proAccessProvider = proAccessProvider
        )

        testDispatcher.scheduler.advanceUntilIdle()
        assertEquals(0, viewModel.uiState.value.completedPastoralCount)

        // Unlock first pastoral achievement
        achievementRepository.unlockAchievement("first_goal")
        viewModel.refresh()
        testDispatcher.scheduler.advanceUntilIdle()

        val state = viewModel.uiState.value
        assertEquals(1, state.completedPastoralCount)
        val firstGoalItem = state.pastoralAchievements.first { it.achievement.id == "first_goal" }
        assertTrue(firstGoalItem.isUnlocked)
    }
}
