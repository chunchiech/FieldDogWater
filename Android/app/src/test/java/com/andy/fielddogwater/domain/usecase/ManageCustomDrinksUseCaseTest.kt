package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.AchievementCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class ManageCustomDrinksUseCaseTest {

    private lateinit var db: AppDatabase
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var achievementRepository: AchievementRepository
    private lateinit var evaluateAchievementsUseCase: EvaluateAchievementsUseCase
    private lateinit var manageCustomDrinksUseCase: ManageCustomDrinksUseCase
    private var isPremium = false

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), Dispatchers.Unconfined)
        achievementRepository = AchievementRepository(db.userAchievementDao(), Dispatchers.Unconfined)
        val challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), Dispatchers.Unconfined)
        val dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)
        val userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)
        val waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)

        evaluateAchievementsUseCase = EvaluateAchievementsUseCase(
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            waterRecordRepository = waterRecordRepository,
            isPremiumUserProvider = { isPremium },
            customDrinksCountProvider = { customDrinkRepository.getAllCustomDrinksSync().size },
            ioDispatcher = Dispatchers.Unconfined
        )

        manageCustomDrinksUseCase = ManageCustomDrinksUseCase(
            customDrinkRepository = customDrinkRepository,
            evaluateAchievementsUseCase = evaluateAchievementsUseCase,
            isPremiumUserProvider = { isPremium },
            ioDispatcher = Dispatchers.Unconfined
        )
    }

    @After
    fun tearDown() {
        db.close()
    }

    @Test
    fun testEmptyNameFailsValidation() = runBlocking {
        isPremium = true
        val result = manageCustomDrinksUseCase.addCustomDrink("   ")
        assertTrue(result.isFailure)
        assertTrue(result.exceptionOrNull() is IllegalArgumentException)
    }

    @Test
    fun testNonProUserBlockedFromAdding() = runBlocking {
        isPremium = false
        val result = manageCustomDrinksUseCase.addCustomDrink("紅玉紅茶")
        assertTrue(result.isFailure)
        assertEquals("PRO_REQUIRED", result.exceptionOrNull()?.message)
    }

    @Test
    fun testProUserAddsCustomDrinkAndUnlocksMasterMixologistAchievement() = runBlocking {
        isPremium = true
        val result = manageCustomDrinksUseCase.addCustomDrink(
            name = "桂花烏龍",
            icon = "cup.and.saucer.fill",
            category = "茶飲",
            hydrationFactor = 0.95
        )

        assertTrue(result.isSuccess)
        val created = result.getOrNull()!!
        assertEquals("桂花烏龍", created.name)
        assertEquals(0.95, created.hydrationCoefficient, 0.001)

        // Verify achievement ach_custom_drink (調飲大師) unlocked
        val unlockedAchIds = achievementRepository.getAllUnlockedAchievementIds()
        assertTrue(unlockedAchIds.contains("ach_custom_drink"))
    }

    @Test
    fun testUpdateAndDeleteCustomDrink() = runBlocking {
        isPremium = true
        val addResult = manageCustomDrinksUseCase.addCustomDrink("黑咖啡", hydrationFactor = 0.9)
        val createdId = addResult.getOrNull()!!.id

        val updateResult = manageCustomDrinksUseCase.updateCustomDrink(
            id = createdId,
            name = "義式濃縮",
            icon = "cup.and.saucer.fill",
            category = "咖啡",
            hydrationFactor = 0.85
        )
        assertTrue(updateResult.isSuccess)
        assertEquals("義式濃縮", updateResult.getOrNull()!!.name)

        val deleteResult = manageCustomDrinksUseCase.deleteCustomDrink(createdId)
        assertTrue(deleteResult.isSuccess)
        assertEquals(0, customDrinkRepository.getAllCustomDrinksSync().size)
    }
}
