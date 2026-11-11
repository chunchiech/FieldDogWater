package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class ResetUserDataUseCaseTest {

    private lateinit var db: AppDatabase
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var achievementRepository: AchievementRepository
    private lateinit var challengeRepository: ChallengeRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var resetUserDataUseCase: ResetUserDataUseCase

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
        .allowMainThreadQueries()
        .build()

        val dispatcher = Dispatchers.Unconfined
        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), dispatcher)
        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), dispatcher)
        achievementRepository = AchievementRepository(db.userAchievementDao(), dispatcher)
        challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), dispatcher)
        userProfileRepository = UserProfileRepository(db.userProfileDao(), dispatcher)

        resetUserDataUseCase = ResetUserDataUseCase(
            waterRecordRepository = waterRecordRepository,
            customDrinkRepository = customDrinkRepository,
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            userProfileRepository = userProfileRepository,
            database = db,
            ioDispatcher = dispatcher
        )
    }

    @After
    fun tearDown() {
        db.close()
    }

    @Test
    fun testResetUserData_ClearsAllRecordsAndResetsProfile() = runBlocking {
        // 1. Populate data
        waterRecordRepository.insertRecord(
            amountMl = 350.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            drinkName = "水",
            timestamp = System.currentTimeMillis()
        )
        customDrinkRepository.insertCustomDrink(
            CustomDrinkEntity(
                id = "custom_1",
                name = "特調蜜茶",
                hydrationCoefficient = 0.9,
                icon = "star.fill"
            )
        )
        achievementRepository.unlockAchievement("ach_first_sip")
        challengeRepository.upsertProgress("chal_3_days", currentDay = 2, isCompleted = false)

        db.unlockedDogDao().unlockDog(UnlockedDogEntity("dog_black"))
        db.awayDogDao().insertAwayDog(AwayDogEntity("dog_white", System.currentTimeMillis()))

        userProfileRepository.saveUserProfile(
            UserProfileEntity(
                dailyGoalMl = 3200.0,
                weightKg = 75.0,
                activityLevel = "veryActive",
                selectedDogId = "dog_black",
                currentStreak = 7,
                longestStreak = 10,
                totalGoalDays = 15,
                volumeUnit = "flOz",
                weightUnit = "lbs",
                countedGoalDatesJson = "[\"2026-10-27\"]",
                retroactiveDatesJson = "[123456789]"
            )
        )

        // Verify data was populated
        assertEquals(1, waterRecordRepository.getAllRecordsSync().size)
        assertEquals(1, customDrinkRepository.getAllCustomDrinksSync().size)
        assertTrue(achievementRepository.isAchievementUnlocked("ach_first_sip"))
        assertEquals(2, challengeRepository.getProgress("chal_3_days")?.currentDay)
        assertTrue(db.unlockedDogDao().isDogUnlockedSync("dog_black"))
        assertTrue(db.awayDogDao().isDogAwaySync("dog_white"))

        // 2. Perform Reset
        resetUserDataUseCase()

        // 3. Verify All Tables Cleared / Reset
        assertEquals(0, waterRecordRepository.getAllRecordsSync().size)
        assertEquals(0, customDrinkRepository.getAllCustomDrinksSync().size)
        assertFalse(achievementRepository.isAchievementUnlocked("ach_first_sip"))
        assertNull(challengeRepository.getProgress("chal_3_days"))

        // Unlocked dogs: only default little white dog is present
        val unlockedDogs = db.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals(1, unlockedDogs.size)
        assertEquals(DogCatalog.littleWhiteDog.id, unlockedDogs.first())

        // Away dogs: empty
        assertEquals(0, db.awayDogDao().getAllAwayDogIdsSync().size)

        // User profile: reset to defaults
        val resetProfile = userProfileRepository.getUserProfile()
        assertEquals(2000.0, resetProfile.dailyGoalMl, 0.01)
        assertEquals(60.0, resetProfile.weightKg, 0.01)
        assertEquals("moderate", resetProfile.activityLevel)
        assertEquals(DogCatalog.littleWhiteDog.id, resetProfile.selectedDogId)
        assertEquals("field_morning_paddy", resetProfile.selectedFieldId)
        assertEquals(0, resetProfile.currentStreak)
        assertEquals(0, resetProfile.longestStreak)
        assertEquals(0, resetProfile.totalGoalDays)
        assertEquals("ml", resetProfile.volumeUnit)
        assertEquals("kg", resetProfile.weightUnit)
        assertEquals("[]", resetProfile.countedGoalDatesJson)
        assertEquals("[]", resetProfile.retroactiveDatesJson)
        assertTrue("onboardingCompleted must remain true so user doesn't get kicked out to onboarding", resetProfile.onboardingCompleted)
    }
}
