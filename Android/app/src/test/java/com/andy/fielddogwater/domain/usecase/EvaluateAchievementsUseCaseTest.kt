package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.AchievementCatalog
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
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
class EvaluateAchievementsUseCaseTest {

    private lateinit var db: AppDatabase
    private lateinit var achievementRepository: AchievementRepository
    private lateinit var challengeRepository: ChallengeRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var useCase: EvaluateAchievementsUseCase
    private var isPremium = false

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        achievementRepository = AchievementRepository(db.userAchievementDao())
        challengeRepository = ChallengeRepository(db.userChallengeProgressDao())
        dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao())
        userProfileRepository = UserProfileRepository(db.userProfileDao())
        waterRecordRepository = WaterRecordRepository(db.waterRecordDao())

        useCase = EvaluateAchievementsUseCase(
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            waterRecordRepository = waterRecordRepository,
            isPremiumUserProvider = { isPremium }
        )
    }

    @After
    fun tearDown() {
        db.close()
    }

    @Test
    fun testFirstDrinkAchievementUnlocksOnFirstDrink() = runBlocking {
        // Initial state: no records, nothing unlocked
        val initial = useCase()
        assertTrue(initial.isEmpty())

        // Add 1 record
        waterRecordRepository.insertRecord(amountMl = 300.0)

        // Evaluate
        val results = useCase()
        val unlockedIds = results.map { it.achievement.id }
        assertTrue(unlockedIds.contains("ach_first_drink"))

        // Verify persisted in repository
        assertTrue(achievementRepository.isAchievementUnlocked("ach_first_drink"))

        // Second evaluation must be idempotent (no duplicate unlock)
        val secondResults = useCase()
        assertFalse(secondResults.any { it.achievement.id == "ach_first_drink" })
    }

    @Test
    fun testFirstGoalPastoralAchievementUnlocksAndRewardsDog() = runBlocking {
        // Update user profile to have 1 total goal day
        userProfileRepository.saveUserProfile(
            UserProfileEntity(
                totalGoalDays = 1,
                currentStreak = 1
            )
        )
        waterRecordRepository.insertRecord(amountMl = 500.0)

        val results = useCase()
        val firstGoalResult = results.firstOrNull { it.achievement.id == "first_goal" }
        assertNotNull("first_goal achievement should be unlocked", firstGoalResult)

        // Pastoral achievement has rewardDog = true -> must reward a dog
        assertNotNull("Reward dog must not be null", firstGoalResult!!.rewardDog)
        val rewardedDogId = firstGoalResult.rewardDog!!.id

        // Verify dog is now unlocked in DogRepository
        val unlockedDogIds = dogRepository.getUnlockedDogIdsSync()
        assertTrue(unlockedDogIds.contains(rewardedDogId))

        // Idempotency check: running again must not re-reward dog
        val repeatResults = useCase()
        assertTrue(repeatResults.none { it.achievement.id == "first_goal" })
    }

    @Test
    fun testStreakAchievementsUnlockAtProperThresholds() = runBlocking {
        userProfileRepository.saveUserProfile(
            UserProfileEntity(
                totalGoalDays = 3,
                currentStreak = 3,
                longestStreak = 3
            )
        )
        waterRecordRepository.insertRecord(amountMl = 300.0)

        val results = useCase()
        val unlockedIds = results.map { it.achievement.id }
        assertTrue(unlockedIds.contains("streak_3"))
        assertTrue(unlockedIds.contains("ach_streak_3"))
        assertFalse(unlockedIds.contains("streak_7"))
    }

    @Test
    fun testPremiumRequiredAchievementsBlockedForFreeUser() = runBlocking {
        // Add 150 liters of water
        waterRecordRepository.insertRecord(amountMl = 150000.0) // 150 liters

        // Free user
        isPremium = false
        val freeResults = useCase()
        val freeIds = freeResults.map { it.achievement.id }
        assertTrue(freeIds.contains("ach_volume_10l"))
        assertTrue(freeIds.contains("ach_volume_50l"))
        assertFalse(freeIds.contains("ach_volume_100l")) // 100L is PRO required

        // Upgrade to PRO
        isPremium = true
        val proResults = useCase()
        val proIds = proResults.map { it.achievement.id }
        assertTrue(proIds.contains("ach_volume_100l"))
    }
}
