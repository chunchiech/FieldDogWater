package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.ChallengeCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class EvaluateChallengesUseCaseTest {

    private lateinit var db: AppDatabase
    private lateinit var challengeRepository: ChallengeRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var useCase: EvaluateChallengesUseCase
    private var isPremium = false

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        challengeRepository = ChallengeRepository(db.userChallengeProgressDao())
        dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao())
        userProfileRepository = UserProfileRepository(db.userProfileDao())

        useCase = EvaluateChallengesUseCase(
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            isPremiumUserProvider = { isPremium }
        )
    }

    @After
    fun tearDown() {
        db.close()
    }

    @Test
    fun testChallengeProgressTracksCurrentStreak() = runBlocking {
        userProfileRepository.saveUserProfile(UserProfileEntity(currentStreak = 4))

        val results = useCase()
        assertTrue(results.isEmpty()) // 4 days < 7 days, none completed

        val p7 = challengeRepository.getProgress("chal_7_days")
        assertNotNull(p7)
        assertEquals(4, p7!!.currentDay)
        assertFalse(p7.isCompleted)
    }

    @Test
    fun testFreeChallengeCompletesAndRewardsDog() = runBlocking {
        userProfileRepository.saveUserProfile(UserProfileEntity(currentStreak = 7))

        val results = useCase()
        val c7 = results.firstOrNull { it.challenge.id == "chal_7_days" }
        assertNotNull("chal_7_days should be completed", c7)
        assertNotNull("chal_7_days reward dog should be returned", c7!!.rewardDog)
        assertEquals("dog_paddy_guardian", c7.rewardDog!!.id)

        // Verify dog unlocked in repository
        assertTrue(dogRepository.getUnlockedDogIdsSync().contains("dog_paddy_guardian"))

        // Verify progress isCompleted = true
        val progress = challengeRepository.getProgress("chal_7_days")
        assertNotNull(progress)
        assertTrue(progress!!.isCompleted)
        assertEquals(7, progress.currentDay)

        // Second run must be idempotent: cannot re-complete or re-reward
        val secondResults = useCase()
        assertTrue(secondResults.none { it.challenge.id == "chal_7_days" })
    }

    @Test
    fun testProChallengeBlockedFromCompletionForFreeUser() = runBlocking {
        isPremium = false
        userProfileRepository.saveUserProfile(UserProfileEntity(currentStreak = 14))

        val results = useCase()
        // chal_14_days is PRO required
        assertFalse("chal_14_days must not complete for free user", results.any { it.challenge.id == "chal_14_days" })

        // But progress should track up to 14
        val p14 = challengeRepository.getProgress("chal_14_days")
        assertNotNull(p14)
        assertEquals(14, p14!!.currentDay)
        assertFalse(p14.isCompleted)

        // Now user upgrades to PRO
        isPremium = true
        val proResults = useCase()
        val c14 = proResults.firstOrNull { it.challenge.id == "chal_14_days" }
        assertNotNull("chal_14_days completes after becoming PRO", c14)
        assertEquals("dog_creek_runner", c14!!.rewardDog!!.id)
        assertTrue(dogRepository.getUnlockedDogIdsSync().contains("dog_creek_runner"))
    }

    @Test
    fun testStreakBreakRecalculatesUncompletedChallenges() = runBlocking {
        // Step 1: streak reaches 5
        userProfileRepository.saveUserProfile(UserProfileEntity(currentStreak = 5))
        useCase()
        assertEquals(5, challengeRepository.getProgress("chal_7_days")!!.currentDay)

        // Step 2: streak breaks down to 1
        userProfileRepository.saveUserProfile(UserProfileEntity(currentStreak = 1))
        useCase()
        assertEquals(1, challengeRepository.getProgress("chal_7_days")!!.currentDay)
    }
}
