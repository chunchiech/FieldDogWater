package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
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
import java.time.LocalTime
import java.time.ZoneId
import java.util.UUID

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class AddRetroactiveWaterRecordUseCaseTest {

    private lateinit var db: AppDatabase
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var dogRepository: DogRepository

    private var isProUser = false

    private lateinit var useCase: AddRetroactiveWaterRecordUseCase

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

        isProUser = false

        useCase = AddRetroactiveWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            isPremiumUserProvider = { isProUser },
            ioDispatcher = Dispatchers.Unconfined
        )
    }

    @After
    fun tearDown() {
        db.close()
    }

    private fun getTimestampFor(date: LocalDate, hour: Int = 12, minute: Minute = 0): Long {
        val zone = ZoneId.systemDefault()
        return date.atTime(LocalTime.of(hour, minute)).atZone(zone).toInstant().toEpochMilli()
    }

    @Test
    fun testNormalRetroactiveLogYesterday() = runBlocking {
        val yesterday = LocalDate.now().minusDays(1)
        val timestamp = getTimestampFor(yesterday, 14, 30)

        val result = useCase(
            amountMl = 250.0,
            drinkId = "water",
            timestamp = timestamp,
            note = "Yesterday afternoon water"
        )

        assertTrue(result.isSuccess)
        val record = result.getOrThrow()
        assertEquals(250.0, record.amountMl, 0.01)
        assertEquals(250.0, record.hydrationAmountMl, 0.01)
        assertEquals(timestamp, record.timestamp)
        assertEquals("Yesterday afternoon water", record.note)
        assertEquals("water", record.drinkTypeId)

        val allRecords = waterRecordRepository.getAllRecordsSync()
        assertEquals(1, allRecords.size)
        assertEquals(record.id, allRecords[0].id)
    }

    @Test
    fun testRetroactiveLogEarlierDate() = runBlocking {
        val fiveDaysAgo = LocalDate.now().minusDays(5)
        val timestamp = getTimestampFor(fiveDaysAgo, 10, 0)

        val result = useCase(
            amountMl = 350.0,
            drinkId = "tea",
            timestamp = timestamp
        )

        assertTrue(result.isSuccess)
        val record = result.getOrThrow()
        assertEquals(350.0, record.amountMl, 0.01)
        // tea hydrationFactor is 0.95
        assertEquals(350.0 * 0.95, record.hydrationAmountMl, 0.01)
        assertEquals(timestamp, record.timestamp)
    }

    @Test
    fun testTodayHydrationUnchangedAfterRetroactiveLog() = runBlocking {
        // Today's drink
        val todayRecord = waterRecordRepository.insertRecord(
            amountMl = 500.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = System.currentTimeMillis()
        )

        val todayBefore = waterRecordRepository.getTodayRecordsSync()
        assertEquals(1, todayBefore.size)
        assertEquals(500.0, todayBefore.sumOf { it.hydrationAmountMl }, 0.01)

        // Retroactively log 1000ml for 3 days ago
        val threeDaysAgo = LocalDate.now().minusDays(3)
        val retroResult = useCase(
            amountMl = 1000.0,
            drinkId = "water",
            timestamp = getTimestampFor(threeDaysAgo)
        )
        assertTrue(retroResult.isSuccess)

        // Today's records and hydration MUST remain completely identical
        val todayAfter = waterRecordRepository.getTodayRecordsSync()
        assertEquals(1, todayAfter.size)
        assertEquals(todayRecord.id, todayAfter[0].id)
        assertEquals(500.0, todayAfter.sumOf { it.hydrationAmountMl }, 0.01)
    }

    @Test
    fun testHistoricalDateStatisticsCorrect() = runBlocking {
        isProUser = true // PRO allows multiple retroactive logs
        val targetDate = LocalDate.now().minusDays(2)

        val before = waterRecordRepository.getRecordsForDateSync(targetDate)
        assertEquals(0, before.size)

        useCase(amountMl = 400.0, drinkId = "water", timestamp = getTimestampFor(targetDate, 9, 0))
        useCase(amountMl = 300.0, drinkId = "lemon_water", timestamp = getTimestampFor(targetDate, 15, 0))

        val after = waterRecordRepository.getRecordsForDateSync(targetDate)
        assertEquals(2, after.size)
        val totalEffective = after.sumOf { it.hydrationAmountMl }
        // 400 * 1.0 + 300 * 0.98 (lemon_water factor) = 694.0
        assertEquals(400.0 * 1.0 + 300.0 * 0.98, totalEffective, 0.01)
    }

    @Test
    fun testCustomDrinkRetroactiveSnapshotPreserved() = runBlocking {
        val custom = CustomDrinkEntity(
            id = "custom_tea_99",
            name = "私房金萱茶",
            icon = "leaf.fill",
            category = "茶飲",
            hydrationCoefficient = 0.95
        )
        customDrinkRepository.insertCustomDrink(custom)

        val twoDaysAgo = LocalDate.now().minusDays(2)
        val result = useCase(
            amountMl = 500.0,
            drinkId = "custom_tea_99",
            timestamp = getTimestampFor(twoDaysAgo, 11, 0)
        )

        assertTrue(result.isSuccess)
        val record = result.getOrThrow()
        assertEquals("私房金萱茶", record.drinkName)
        assertEquals("leaf.fill", record.drinkIcon)
        assertEquals(0.95, record.hydrationFactor, 0.001)
        assertEquals(475.0, record.hydrationAmountMl, 0.01)
    }

    @Test
    fun testDeleteOrUpdateCustomDrinkDoesNotAffectRetroactiveRecord() = runBlocking {
        val custom = CustomDrinkEntity(
            id = "custom_coffee_10",
            name = "招牌耶加雪菲",
            icon = "cup.and.saucer.fill",
            category = "咖啡",
            hydrationCoefficient = 0.90
        )
        customDrinkRepository.insertCustomDrink(custom)

        val yesterday = LocalDate.now().minusDays(1)
        val result = useCase(
            amountMl = 400.0,
            drinkId = "custom_coffee_10",
            timestamp = getTimestampFor(yesterday, 8, 30)
        )
        assertTrue(result.isSuccess)

        // Delete the custom drink from catalog
        customDrinkRepository.deleteCustomDrinkById("custom_coffee_10")
        assertEquals(0, customDrinkRepository.getAllCustomDrinksSync().size)

        // Query historical record from Room
        val saved = waterRecordRepository.getAllRecordsSync().first { it.id == result.getOrThrow().id }
        assertEquals("招牌耶加雪菲", saved.drinkName)
        assertEquals("cup.and.saucer.fill", saved.drinkIcon)
        assertEquals(0.90, saved.hydrationFactor, 0.001)
        assertEquals(360.0, saved.hydrationAmountMl, 0.01)
    }

    @Test
    fun testFreeUserVsProUserCooldownAndAdUnlock() = runBlocking {
        var currentTime = 1_000_000L
        val cooldownManager = com.andy.fielddogwater.cooldown.RecordCooldownManager(timeProvider = { currentTime })
        val customUseCase = AddRetroactiveWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            isPremiumUserProvider = { isProUser },
            cooldownManager = cooldownManager,
            ioDispatcher = Dispatchers.Unconfined
        )

        isProUser = false
        val twoDaysAgo = LocalDate.now().minusDays(2)
        val threeDaysAgo = LocalDate.now().minusDays(3)

        // 1st log for free user -> Succeeds & starts 900s cooldown
        val firstResult = customUseCase(amountMl = 300.0, drinkId = "water", timestamp = getTimestampFor(twoDaysAgo))
        assertTrue(firstResult.isSuccess)
        assertTrue(cooldownManager.isCoolingDown.value)
        assertEquals(900, cooldownManager.remainingSeconds.value)
        assertFalse(cooldownManager.canAddNewRecord(isPro = false))
        assertTrue(cooldownManager.canWatchAdForExtraRecord(isPro = false))

        // 2nd log during cooldown for free user -> Fails with COOLDOWN_ACTIVE
        val secondResult = customUseCase(amountMl = 300.0, drinkId = "water", timestamp = getTimestampFor(threeDaysAgo))
        assertTrue(secondResult.isFailure)
        assertEquals("COOLDOWN_ACTIVE", secondResult.exceptionOrNull()?.message)

        // Watch Rewarded Ad -> Unlocks 1 extra record allowance without resetting original cooldown
        val originalExpiry = cooldownManager.getExpiryTimestampForTesting()
        val rewardClaimed = cooldownManager.claimAdRewardForExtraRecord(isPro = false)
        assertTrue(rewardClaimed)
        assertEquals(originalExpiry, cooldownManager.getExpiryTimestampForTesting())
        assertTrue(cooldownManager.canAddNewRecord(isPro = false))
        assertFalse(cooldownManager.canWatchAdForExtraRecord(isPro = false)) // only 1 ad claim per cycle

        // Extra log with ad allowance -> Succeeds and consumes allowance
        val thirdResult = customUseCase(amountMl = 300.0, drinkId = "water", timestamp = getTimestampFor(threeDaysAgo))
        assertTrue(thirdResult.isSuccess)
        assertEquals(0, cooldownManager.extraAdAllowance.value)
        assertEquals(originalExpiry, cooldownManager.getExpiryTimestampForTesting()) // Cooldown continued running!

        // Subsequent log before expiry -> Blocked again
        val fourthResult = customUseCase(amountMl = 300.0, drinkId = "water", timestamp = getTimestampFor(threeDaysAgo))
        assertTrue(fourthResult.isFailure)
        assertEquals("COOLDOWN_ACTIVE", fourthResult.exceptionOrNull()?.message)

        // Upgrade to PRO -> Unlimited adds, never blocked by cooldown
        isProUser = true
        assertTrue(cooldownManager.canAddNewRecord(isPro = true))
        val proResult = customUseCase(amountMl = 300.0, drinkId = "water", timestamp = getTimestampFor(threeDaysAgo))
        assertTrue(proResult.isSuccess)
    }

    @Test
    fun testBoundaryPastDateVsToday() = runBlocking {
        val zone = ZoneId.systemDefault()
        val startOfToday = LocalDate.now().atStartOfDay(zone).toInstant().toEpochMilli()

        // Exactly at startOfToday or in future -> Fails
        val todayResult = useCase(amountMl = 250.0, drinkId = "water", timestamp = startOfToday)
        assertTrue(todayResult.isFailure)

        // 1 ms before startOfToday -> Valid past date!
        val pastResult = useCase(amountMl = 250.0, drinkId = "water", timestamp = startOfToday - 1)
        assertTrue(pastResult.isSuccess)
    }

    @Test
    fun testDuplicateRetroactiveOperationDoesNotCauseDuplicateGoalCount() = runBlocking {
        val profile = userProfileRepository.getUserProfile()
        userProfileRepository.saveUserProfile(profile.copy(dailyGoalMl = 1000.0))

        val yesterday = LocalDate.now().minusDays(1)
        isProUser = true // Use PRO to test multiple logs without quota block

        // 1st log: 1000ml -> Reaches goal for yesterday!
        useCase(amountMl = 1000.0, drinkId = "water", timestamp = getTimestampFor(yesterday, 10, 0))
        val profileAfterFirst = userProfileRepository.getUserProfile()
        assertEquals(1, profileAfterFirst.totalGoalDays)

        // 2nd log on same yesterday: 500ml -> Goal already reached yesterday, must NOT increment goal days again
        useCase(amountMl = 500.0, drinkId = "water", timestamp = getTimestampFor(yesterday, 16, 0))
        val profileAfterSecond = userProfileRepository.getUserProfile()
        assertEquals(1, profileAfterSecond.totalGoalDays)
    }
}
typealias Minute = Int
