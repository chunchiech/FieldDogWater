package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.AchievementCatalog
import com.andy.fielddogwater.catalog.ChallengeCatalog
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.Dispatchers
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
import java.time.LocalDate
import java.time.ZoneId

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class HydrationSettlementPipelineAuditTest {

    private lateinit var db: AppDatabase
    private lateinit var achievementRepository: AchievementRepository
    private lateinit var challengeRepository: ChallengeRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository

    private lateinit var completeDailyGoalUseCase: CompleteDailyGoalUseCase
    private lateinit var evaluateAchievementsUseCase: EvaluateAchievementsUseCase
    private lateinit var evaluateChallengesUseCase: EvaluateChallengesUseCase
    private lateinit var settlementPipeline: EvaluateHydrationSettlementUseCase

    private var isPremium = false

    private fun localDateToEpochMilli(date: LocalDate): Long {
        return date.atStartOfDay(ZoneId.systemDefault()).toInstant().toEpochMilli() + 3600_000L
    }

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        achievementRepository = AchievementRepository(db.userAchievementDao(), Dispatchers.Unconfined)
        challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), Dispatchers.Unconfined)
        dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)
        userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)
        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)

        completeDailyGoalUseCase = CompleteDailyGoalUseCase(
            userProfileRepository = userProfileRepository,
            waterRecordRepository = waterRecordRepository,
            dogRepository = dogRepository
        )

        evaluateAchievementsUseCase = EvaluateAchievementsUseCase(
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            waterRecordRepository = waterRecordRepository,
            isPremiumUserProvider = { isPremium }
        )

        evaluateChallengesUseCase = EvaluateChallengesUseCase(
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            isPremiumUserProvider = { isPremium }
        )

        settlementPipeline = EvaluateHydrationSettlementUseCase(
            completeDailyGoalUseCase = completeDailyGoalUseCase,
            evaluateAchievementsUseCase = evaluateAchievementsUseCase,
            evaluateChallengesUseCase = evaluateChallengesUseCase
        )

        runBlocking {
            userProfileRepository.saveUserProfile(
                UserProfileEntity(
                    id = UserProfileEntity.DEFAULT_PROFILE_ID,
                    dailyGoalMl = 2000.0,
                    currentStreak = 0,
                    longestStreak = 0,
                    totalGoalDays = 0
                )
            )
            dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        }
    }

    @After
    fun tearDown() {
        db.close()
    }

    // 1. 第一次喝水 (First drink logs ach_first_drink)
    @Test
    fun testScenario1_FirstDrinkSettlement() = runBlocking {
        waterRecordRepository.insertRecord(
            amountMl = 300.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = localDateToEpochMilli(LocalDate.now()),
            note = "Morning water"
        )

        val result = settlementPipeline()

        val unlockedAchIds = achievementRepository.getAllUnlockedAchievementIds()
        assertTrue(unlockedAchIds.contains("ach_first_drink"))
        assertFalse(unlockedAchIds.contains("first_goal")) // goal not reached yet
    }

    // 2. 當日達成喝水目標 (Daily goal reached unlocks first_goal and rewards dog)
    @Test
    fun testScenario2_DailyGoalReachedSettlement() = runBlocking {
        waterRecordRepository.insertRecord(
            amountMl = 2000.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = localDateToEpochMilli(LocalDate.now()),
            note = "Met goal"
        )

        val result = settlementPipeline()

        val unlockedAchIds = achievementRepository.getAllUnlockedAchievementIds()
        assertTrue(unlockedAchIds.contains("first_goal"))
        assertTrue(unlockedAchIds.contains("ach_first_goal"))
        assertTrue(unlockedAchIds.contains("ach_first_drink"))

        // Verify rural dog rewarded
        val unlockedDogs = dogRepository.getUnlockedDogIdsSync()
        assertTrue(unlockedDogs.size >= 2)
    }

    // 3. 連續達標達到成就門檻 (3-day streak unlocks streak_3 & ach_streak_3)
    @Test
    fun testScenario3_StreakAchievementSettlement() = runBlocking {
        userProfileRepository.saveUserProfile(
            userProfileRepository.getUserProfile().copy(
                totalGoalDays = 3,
                currentStreak = 3,
                longestStreak = 3
            )
        )

        settlementPipeline()

        val unlockedAchIds = achievementRepository.getAllUnlockedAchievementIds()
        assertTrue(unlockedAchIds.contains("streak_3"))
        assertTrue(unlockedAchIds.contains("ach_streak_3"))
    }

    // 4. 挑戰完成並發放指定獎勵 (7-day streak completes chal_7_days and rewards dog_paddy_guardian)
    @Test
    fun testScenario4_ChallengeCompletionAndDogReward() = runBlocking {
        userProfileRepository.saveUserProfile(
            userProfileRepository.getUserProfile().copy(
                currentStreak = 7,
                totalGoalDays = 7
            )
        )

        val result = settlementPipeline()

        val progress = challengeRepository.getProgress("chal_7_days")
        assertNotNull(progress)
        assertTrue(progress!!.isCompleted)
        assertEquals(7, progress.currentDay)

        // Verify reward dog_paddy_guardian unlocked
        val unlockedDogs = dogRepository.getUnlockedDogIdsSync()
        assertTrue(unlockedDogs.contains("dog_paddy_guardian"))
    }

    // 5. 同一事件重複結算 (Idempotent settlement: re-evaluating produces zero duplicate rewards)
    @Test
    fun testScenario5_IdempotentSettlement() = runBlocking {
        waterRecordRepository.insertRecord(
            amountMl = 2000.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = localDateToEpochMilli(LocalDate.now()),
            note = "Goal reached"
        )

        val result1 = settlementPipeline()
        val dogCountAfterFirst = dogRepository.getUnlockedDogIdsSync().size
        val achCountAfterFirst = achievementRepository.getAllUnlockedAchievementIds().size

        // Run settlement again immediately
        val result2 = settlementPipeline()
        val dogCountAfterSecond = dogRepository.getUnlockedDogIdsSync().size
        val achCountAfterSecond = achievementRepository.getAllUnlockedAchievementIds().size

        assertEquals(dogCountAfterFirst, dogCountAfterSecond)
        assertEquals(achCountAfterFirst, achCountAfterSecond)
        assertTrue(result2.newlyUnlockedAchievements.isEmpty())
        assertTrue(result2.newlyCompletedChallenges.isEmpty())
    }

    // 6. 使用者沒有 PRO 資格 (Non-pro user blocked from PRO achievements/challenges)
    @Test
    fun testScenario6_NonProUserBlockedFromProUnlocks() = runBlocking {
        isPremium = false
        userProfileRepository.saveUserProfile(
            userProfileRepository.getUserProfile().copy(
                currentStreak = 14,
                totalGoalDays = 14
            )
        )
        // Add 100 liters of water
        waterRecordRepository.insertRecord(
            amountMl = 100000.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = localDateToEpochMilli(LocalDate.now()),
            note = "100L"
        )

        settlementPipeline()

        val unlockedAchIds = achievementRepository.getAllUnlockedAchievementIds()
        assertFalse(unlockedAchIds.contains("ach_volume_100l")) // PRO achievement blocked

        val chal14Progress = challengeRepository.getProgress("chal_14_days")
        assertNotNull(chal14Progress)
        assertFalse(chal14Progress!!.isCompleted) // PRO challenge blocked from completion
        assertFalse(dogRepository.getUnlockedDogIdsSync().contains("dog_creek_runner"))

        // Now activate PRO and settle again
        isPremium = true
        settlementPipeline()

        val unlockedAfterPro = achievementRepository.getAllUnlockedAchievementIds()
        assertTrue(unlockedAfterPro.contains("ach_volume_100l")) // Now unlocked!
        val chal14AfterPro = challengeRepository.getProgress("chal_14_days")
        assertTrue(chal14AfterPro!!.isCompleted)
        assertTrue(dogRepository.getUnlockedDogIdsSync().contains("dog_creek_runner"))
    }

    // 7. 使用者新增與刪除喝水紀錄 (Adding and deleting records reflects correctly)
    @Test
    fun testScenario7_AddAndDeleteRecordReflectsInSettlement() = runBlocking {
        val record = waterRecordRepository.insertRecord(
            amountMl = 500.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = localDateToEpochMilli(LocalDate.now()),
            note = "To be deleted"
        )
        settlementPipeline()
        assertEquals(1, waterRecordRepository.getAllRecordsSync().size)

        // Delete record
        waterRecordRepository.deleteRecordById(record.id)
        assertEquals(0, waterRecordRepository.getAllRecordsSync().size)
    }

    // 8. 喝水目標變更 (Changing daily goal triggers goal completion settlement)
    @Test
    fun testScenario8_GoalChangeSettlement() = runBlocking {
        // Daily goal is 2000. User drinks 1500.
        waterRecordRepository.insertRecord(
            amountMl = 1500.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = localDateToEpochMilli(LocalDate.now()),
            note = "Partial"
        )
        val initialResult = settlementPipeline()
        assertEquals(DailyGoalCompletionResult.NotReached, initialResult.goalResult)

        // Lower goal to 1200ml
        userProfileRepository.saveUserProfile(
            userProfileRepository.getUserProfile().copy(dailyGoalMl = 1200.0)
        )
        val afterLowerGoalResult = settlementPipeline()
        assertTrue(afterLowerGoalResult.goalResult is DailyGoalCompletionResult.NewEncounter)
        assertTrue(achievementRepository.getAllUnlockedAchievementIds().contains("first_goal"))
    }

    // 9. 跨日邊界 (Separate calendar dates handled properly)
    @Test
    fun testScenario9_CrossDaySettlement() = runBlocking {
        val yesterday = LocalDate.now().minusDays(1)
        val today = LocalDate.now()

        waterRecordRepository.insertRecord(
            amountMl = 2000.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            note = "Yesterday",
            timestamp = localDateToEpochMilli(yesterday)
        )
        val resultYesterday = completeDailyGoalUseCase(yesterday)
        assertTrue(resultYesterday is DailyGoalCompletionResult.NewEncounter)

        // Adopt yesterday's encountered dog
        val encounteredDog = (resultYesterday as DailyGoalCompletionResult.NewEncounter).dog
        dogRepository.unlockDog(encounteredDog.id)
        userProfileRepository.clearPendingEncounterDog()

        waterRecordRepository.insertRecord(
            amountMl = 2000.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            note = "Today",
            timestamp = localDateToEpochMilli(today)
        )
        val resultToday = completeDailyGoalUseCase(today)
        assertTrue(resultToday is DailyGoalCompletionResult.NewEncounter)
    }

    // 10. 升級後結算 (Settlement operates cleanly on database with existing data)
    @Test
    fun testScenario10_SettlementAfterDatabaseUpgrade() = runBlocking {
        // Simulate migrated user profile and legacy records
        userProfileRepository.saveUserProfile(
            UserProfileEntity(
                id = UserProfileEntity.DEFAULT_PROFILE_ID,
                dailyGoalMl = 2000.0,
                currentStreak = 5,
                longestStreak = 10,
                totalGoalDays = 8
            )
        )
        dogRepository.unlockDog("dog_black_hero")
        waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            note = "Log",
            timestamp = localDateToEpochMilli(LocalDate.now())
        )

        val result = settlementPipeline()
        val unlockedAchIds = achievementRepository.getAllUnlockedAchievementIds()

        // 8 goal days unlocks goal_7 and first_goal
        assertTrue(unlockedAchIds.contains("first_goal"))
        assertTrue(unlockedAchIds.contains("goal_7"))
    }
}
