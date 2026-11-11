package com.andy.fielddogwater.cooldown

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.AddRetroactiveWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.AddWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.UpdateWaterRecordUseCase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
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
class UnifiedRecordCooldownIntegrationTest {

    private lateinit var db: AppDatabase
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var proAccessProvider: SimpleProAccessProvider

    private var currentTime = 1_000_000L
    private lateinit var sharedCooldownManager: RecordCooldownManager

    private lateinit var addWaterRecordUseCase: AddWaterRecordUseCase
    private lateinit var addRetroactiveWaterRecordUseCase: AddRetroactiveWaterRecordUseCase
    private lateinit var updateWaterRecordUseCase: UpdateWaterRecordUseCase
    private lateinit var deleteWaterRecordUseCase: DeleteWaterRecordUseCase

    @Before
    fun setUp() {
        currentTime = 1_000_000L
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)
        userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)
        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), Dispatchers.Unconfined)
        dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)
        proAccessProvider = SimpleProAccessProvider(false)

        sharedCooldownManager = RecordCooldownManager(timeProvider = { currentTime })

        addWaterRecordUseCase = AddWaterRecordUseCase(
            repository = waterRecordRepository,
            cooldownManager = sharedCooldownManager,
            proAccessProvider = proAccessProvider
        )

        addRetroactiveWaterRecordUseCase = AddRetroactiveWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            isPremiumUserProvider = { proAccessProvider.isPro },
            cooldownManager = sharedCooldownManager,
            ioDispatcher = Dispatchers.Unconfined
        )

        updateWaterRecordUseCase = UpdateWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            proAccessProvider = proAccessProvider
        )

        deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository)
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
    fun testUnifiedCooldown_AcrossAllEntryPoints() = runBlocking {
        proAccessProvider.setPro(false)

        // All entry points initially open
        assertTrue(sharedCooldownManager.canAddNewRecord(isPro = false))
        assertFalse(sharedCooldownManager.canWatchAdForExtraRecord(isPro = false))

        // 1. User logs water via Entry Point A (HomeScreen Quick Add preset)
        val quickRecord = addWaterRecordUseCase(amountMl = 250.0, drinkTypeId = "water", timestamp = currentTime)
        assertNotNull(quickRecord)

        // Shared cooldown immediately starts!
        assertTrue(sharedCooldownManager.isCoolingDown.value)
        assertEquals(900, sharedCooldownManager.remainingSeconds.value)
        val originalExpiry = sharedCooldownManager.getExpiryTimestampForTesting()

        // 2. Both Entry Point A (Quick Add) and Entry Point B (Custom) are blocked
        assertFalse(sharedCooldownManager.canAddNewRecord(isPro = false))
        try {
            addWaterRecordUseCase(amountMl = 350.0, drinkTypeId = "water", timestamp = currentTime + 1000L)
            fail("Expected IllegalStateException due to active cooldown")
        } catch (e: IllegalStateException) {
            assertEquals("COOLDOWN_ACTIVE", e.message)
        }

        // 3. Entry Point C (History Retroactive Add) is ALSO blocked! (Shared Quota)
        val retroResult = addRetroactiveWaterRecordUseCase(
            amountMl = 500.0,
            drinkId = "water",
            timestamp = pastTimestamp(1)
        )
        assertTrue(retroResult.isFailure)
        assertEquals("COOLDOWN_ACTIVE", retroResult.exceptionOrNull()?.message)

        // 4. Watch Rewarded Ad -> Unlocks 1 extra record without resetting original cooldown
        currentTime += 60_000L // 1 minute passed
        sharedCooldownManager.updateState(currentTime)
        assertEquals(840, sharedCooldownManager.remainingSeconds.value)

        val adClaimed = sharedCooldownManager.claimAdRewardForExtraRecord(isPro = false, now = currentTime)
        assertTrue(adClaimed)
        assertEquals(originalExpiry, sharedCooldownManager.getExpiryTimestampForTesting()) // Cooldown timer preserved!
        assertTrue(sharedCooldownManager.canAddNewRecord(isPro = false))
        assertEquals(1, sharedCooldownManager.extraAdAllowance.value)

        // 5. Use the unlocked +1 allowance at Entry Point C (Retroactive Add)
        val retroSuccess = addRetroactiveWaterRecordUseCase(
            amountMl = 500.0,
            drinkId = "water",
            timestamp = pastTimestamp(1)
        )
        assertTrue(retroSuccess.isSuccess)
        assertEquals(0, sharedCooldownManager.extraAdAllowance.value)
        assertEquals(originalExpiry, sharedCooldownManager.getExpiryTimestampForTesting()) // Cooldown still untouched!

        // 6. After consuming ad allowance, all entry points are blocked again until 900s finishes
        assertFalse(sharedCooldownManager.canAddNewRecord(isPro = false))
        assertFalse(sharedCooldownManager.canWatchAdForExtraRecord(isPro = false))

        try {
            addWaterRecordUseCase(amountMl = 250.0, timestamp = currentTime + 2000L)
            fail("Expected IllegalStateException")
        } catch (e: IllegalStateException) {
            assertEquals("COOLDOWN_ACTIVE", e.message)
        }

        val retroBlockedAgain = addRetroactiveWaterRecordUseCase(
            amountMl = 250.0,
            drinkId = "water",
            timestamp = pastTimestamp(2)
        )
        assertTrue(retroBlockedAgain.isFailure)
        assertEquals("COOLDOWN_ACTIVE", retroBlockedAgain.exceptionOrNull()?.message)
    }

    @Test
    fun testEditAndDelete_DoNotConsumeAllowanceOrAlterCooldown() = runBlocking {
        proAccessProvider.setPro(false)

        // Add 1st record -> starts cooldown
        val record = addWaterRecordUseCase(amountMl = 300.0, drinkTypeId = "water", timestamp = currentTime)
        val originalExpiry = sharedCooldownManager.getExpiryTimestampForTesting()
        assertTrue(sharedCooldownManager.isCoolingDown.value)

        // Watch Rewarded Ad to get 1 bonus allowance
        sharedCooldownManager.claimAdRewardForExtraRecord(isPro = false, now = currentTime)
        assertEquals(1, sharedCooldownManager.extraAdAllowance.value)

        // Advance 100 seconds
        currentTime += 100_000L
        sharedCooldownManager.updateState(currentTime)

        // Edit the existing record
        val editResult = updateWaterRecordUseCase(
            recordId = record.id,
            amountMl = 450.0,
            drinkId = "water",
            timestamp = record.timestamp,
            note = "Edited"
        )
        assertTrue(editResult.isSuccess)

        // Allowance and cooldown expiry MUST BE COMPLETELY UNAFFECTED by editing!
        assertEquals(1, sharedCooldownManager.extraAdAllowance.value)
        assertEquals(originalExpiry, sharedCooldownManager.getExpiryTimestampForTesting())
        assertTrue(sharedCooldownManager.hasUsedAdBonus.value)

        // Delete the existing record
        deleteWaterRecordUseCase(record.id)

        // Allowance and cooldown expiry MUST BE COMPLETELY UNAFFECTED by deleting!
        assertEquals(1, sharedCooldownManager.extraAdAllowance.value)
        assertEquals(originalExpiry, sharedCooldownManager.getExpiryTimestampForTesting())
        assertTrue(sharedCooldownManager.hasUsedAdBonus.value)
    }

    @Test
    fun testProUser_HasUnlimitedRecords_AcrossAllEntryPoints_NoCooldown() = runBlocking {
        proAccessProvider.setPro(true)

        // Entry Point A: Quick add 1
        val r1 = addWaterRecordUseCase(amountMl = 250.0, timestamp = currentTime)
        assertNotNull(r1)
        assertFalse(sharedCooldownManager.isCoolingDown.value)

        // Entry Point A: Quick add 2 immediately
        val r2 = addWaterRecordUseCase(amountMl = 500.0, timestamp = currentTime + 100L)
        assertNotNull(r2)
        assertFalse(sharedCooldownManager.isCoolingDown.value)

        // Entry Point C: Retroactive add immediately
        val r3 = addRetroactiveWaterRecordUseCase(
            amountMl = 350.0,
            drinkId = "water",
            timestamp = pastTimestamp(1)
        )
        assertTrue(r3.isSuccess)
        assertFalse(sharedCooldownManager.isCoolingDown.value)

        val allRecords = waterRecordRepository.getAllRecordsSync()
        assertEquals(3, allRecords.size)
    }
}
