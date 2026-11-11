package com.andy.fielddogwater.features.challenges

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.EvaluateChallengesUseCase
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
class ChallengesViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var db: AppDatabase
    private lateinit var challengeRepository: ChallengeRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var evaluateUseCase: EvaluateChallengesUseCase
    private val proAccessProvider = SimpleProAccessProvider(initialPro = false)

    @Before
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), Dispatchers.Unconfined)
        val dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)
        userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)

        evaluateUseCase = EvaluateChallengesUseCase(
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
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
    fun testInitialUiState() = runBlocking {
        val viewModel = ChallengesViewModel(
            challengeRepository = challengeRepository,
            evaluateChallengesUseCase = evaluateUseCase,
            proAccessProvider = proAccessProvider
        )

        testDispatcher.scheduler.advanceUntilIdle()

        val state = viewModel.uiState.value
        assertEquals(10, state.challenges.size)
        assertFalse(state.isProUnlocked)
    }

    @Test
    fun testChallengeProgressUpdatesUiState() = runBlocking {
        val viewModel = ChallengesViewModel(
            challengeRepository = challengeRepository,
            evaluateChallengesUseCase = evaluateUseCase,
            proAccessProvider = proAccessProvider
        )

        testDispatcher.scheduler.advanceUntilIdle()

        // Update streak in profile and trigger evaluation
        val currentProfile = userProfileRepository.getUserProfile()
        userProfileRepository.saveUserProfile(currentProfile.copy(currentStreak = 3))
        viewModel.checkChallenges()
        testDispatcher.scheduler.advanceUntilIdle()

        val chal7 = viewModel.uiState.value.challenges.first { it.challenge.id == "chal_7_days" }
        assertEquals(3, chal7.currentDay)
        assertEquals(7, chal7.durationDays)
        assertEquals(3f / 7f, chal7.progress, 0.001f)
        assertFalse(chal7.isCompleted)
    }
}
