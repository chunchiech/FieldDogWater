package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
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
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class UpdateWaterRecordUseCaseTest {

    private lateinit var db: AppDatabase
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var updateWaterRecordUseCase: UpdateWaterRecordUseCase
    private val proAccessProvider = SimpleProAccessProvider(initialPro = false)

    @Before
    fun setUp() {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)
        userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)
        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), Dispatchers.Unconfined)
        dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)

        updateWaterRecordUseCase = UpdateWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            proAccessProvider = proAccessProvider
        )
    }

    @After
    fun tearDown() {
        db.close()
    }

    private fun pastTimestamp(daysAgo: Long = 1): Long {
        val date = LocalDate.now().minusDays(daysAgo)
        val zone = ZoneId.systemDefault()
        return date.atTime(LocalTime.of(12, 0)).atZone(zone).toInstant().toEpochMilli()
    }

    @Test
    fun testUpdateRecordSuccess_CalculatesFactorAndSnapshot() = runBlocking {
        // Insert initial record
        val initial = waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = pastTimestamp(1),
            drinkName = "白開水"
        )

        // Update to tea (factor 0.95)
        val result = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 400.0,
            drinkId = "tea",
            timestamp = pastTimestamp(1),
            note = "午後喝茶"
        )

        assertTrue(result.isSuccess)
        val updated = result.getOrThrow()
        assertEquals(400.0, updated.amountMl, 0.01)
        assertEquals(380.0, updated.hydrationAmountMl, 0.01) // 400 * 0.95
        assertEquals("tea", updated.drinkTypeId)
        assertEquals("無糖茶", updated.drinkName)
        assertEquals("午後喝茶", updated.note)
    }

    @Test
    fun testUpdateRecord_ZeroOrNegativeAmount_Fails() = runBlocking {
        val initial = waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water"
        )

        val resultZero = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 0.0,
            drinkId = "water",
            timestamp = pastTimestamp(1)
        )
        assertTrue(resultZero.isFailure)

        val resultNegative = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = -50.0,
            drinkId = "water",
            timestamp = pastTimestamp(1)
        )
        assertTrue(resultNegative.isFailure)
    }

    @Test
    fun testUpdateRecord_FutureTimestamp_Fails() = runBlocking {
        val initial = waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water"
        )

        val futureTimestamp = System.currentTimeMillis() + 86400000L * 2
        val result = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 250.0,
            drinkId = "water",
            timestamp = futureTimestamp
        )

        assertTrue(result.isFailure)
        assertEquals("Cannot set record timestamp in the future", result.exceptionOrNull()?.message)
    }

    @Test
    fun testUpdateRecord_ProDrinkRequiresPro_FreeUserBlocked() = runBlocking {
        proAccessProvider.setPro(false)
        val initial = waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water"
        )

        // lemon_water is a PRO drink
        val result = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 250.0,
            drinkId = "lemon_water",
            timestamp = pastTimestamp(1)
        )

        assertTrue(result.isFailure)
        assertEquals("PRO_REQUIRED", result.exceptionOrNull()?.message)
    }

    @Test
    fun testUpdateRecord_ProDrinkAllowsProUser() = runBlocking {
        proAccessProvider.setPro(true)
        val initial = waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water"
        )

        val result = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 300.0,
            drinkId = "lemon_water",
            timestamp = pastTimestamp(1)
        )

        assertTrue(result.isSuccess)
        val updated = result.getOrThrow()
        assertEquals(300.0, updated.amountMl, 0.01)
        assertEquals("lemon_water", updated.drinkTypeId)
        assertEquals(0.98, updated.hydrationFactor, 0.01)
    }

    @Test
    fun testUpdateRecord_CustomDrinkRequiresPro() = runBlocking {
        // Save a custom drink
        customDrinkRepository.insertCustomDrink(
            CustomDrinkEntity(
                id = "custom_test_1",
                name = "冬瓜檸檬",
                hydrationCoefficient = 0.90,
                icon = "cup.and.saucer.fill"
            )
        )

        val initial = waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water"
        )

        // Free user attempts to use custom drink
        proAccessProvider.setPro(false)
        val freeResult = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 350.0,
            drinkId = "custom_test_1",
            timestamp = pastTimestamp(1)
        )
        assertTrue(freeResult.isFailure)
        assertEquals("PRO_REQUIRED", freeResult.exceptionOrNull()?.message)

        // PRO user succeeds
        proAccessProvider.setPro(true)
        val proResult = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 350.0,
            drinkId = "custom_test_1",
            timestamp = pastTimestamp(1)
        )
        assertTrue(proResult.isSuccess)
        val updated = proResult.getOrThrow()
        assertEquals("冬瓜檸檬", updated.drinkName)
        assertEquals(0.90, updated.hydrationFactor, 0.01)
        assertEquals(315.0, updated.hydrationAmountMl, 0.01) // 350 * 0.90
    }

    @Test
    fun testUpdateRecord_GoalAchievementOnHistoricalDate_RestoresAwayDog() = runBlocking {
        // Setup initial user profile with dailyGoal = 1000.0 ml
        val initialProfile = userProfileRepository.getUserProfile().copy(dailyGoalMl = 1000.0)
        db.userProfileDao().insertOrUpdate(initialProfile)

        // Put a dog away
        db.awayDogDao().insertAwayDog(AwayDogEntity(dogId = "away_dog_test"))
        assertEquals(listOf("away_dog_test"), dogRepository.getAwayDogIdsSync())

        // Insert historical record of 500 ml
        val initial = waterRecordRepository.insertRecord(
            amountMl = 500.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(2)
        )

        // Update record to 1200 ml, achieving goal
        val result = updateWaterRecordUseCase(
            recordId = initial.id,
            amountMl = 1200.0,
            drinkId = "water",
            timestamp = pastTimestamp(2)
        )
        assertTrue(result.isSuccess)

        // Away dog should now be restored
        assertTrue(dogRepository.getAwayDogIdsSync().isEmpty())
    }

    @Test
    fun testUpdateRecord_HistoricalDate_DoesNotAffectTodayIntake() = runBlocking {
        // Today's record: 600 ml
        val todayTimestamp = System.currentTimeMillis()
        waterRecordRepository.insertRecord(
            amountMl = 600.0,
            drinkTypeId = "water",
            timestamp = todayTimestamp
        )

        // Past record: 200 ml
        val pastRecord = waterRecordRepository.insertRecord(
            amountMl = 200.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(3)
        )

        // Update past record to 2000 ml
        val updateResult = updateWaterRecordUseCase(
            recordId = pastRecord.id,
            amountMl = 2000.0,
            drinkId = "water",
            timestamp = pastTimestamp(3)
        )
        assertTrue(updateResult.isSuccess)

        // Verify today's intake remains exactly 600 ml
        val todayRecords = waterRecordRepository.getTodayRecordsSync()
        assertEquals(1, todayRecords.size)
        assertEquals(600.0, todayRecords.sumOf { it.hydrationAmountMl }, 0.01)
    }
}
