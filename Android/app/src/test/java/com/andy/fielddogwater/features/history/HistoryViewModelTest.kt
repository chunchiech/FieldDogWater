package com.andy.fielddogwater.features.history

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.cooldown.RecordCooldownManager
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.AddRetroactiveWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetWaterHistoryUseCase
import com.andy.fielddogwater.domain.usecase.UpdateWaterRecordUseCase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import java.time.LocalDate
import java.time.LocalTime
import java.time.YearMonth
import java.time.ZoneId

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class HistoryViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var db: AppDatabase
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var getWaterHistoryUseCase: GetWaterHistoryUseCase
    private lateinit var deleteWaterRecordUseCase: DeleteWaterRecordUseCase
    private lateinit var addRetroactiveWaterRecordUseCase: AddRetroactiveWaterRecordUseCase
    private lateinit var updateWaterRecordUseCase: UpdateWaterRecordUseCase
    private val proAccessProvider = SimpleProAccessProvider(initialPro = false)
    private var currentTime = 1_000_000L
    private lateinit var cooldownManager: RecordCooldownManager

    @Before
    fun setUp() {
        Dispatchers.setMain(testDispatcher)
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), Dispatchers.Unconfined)
        userProfileRepository = UserProfileRepository(db.userProfileDao(), Dispatchers.Unconfined)
        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), Dispatchers.Unconfined)
        dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), Dispatchers.Unconfined)
        currentTime = 1_000_000L
        cooldownManager = RecordCooldownManager(timeProvider = { currentTime })

        getWaterHistoryUseCase = GetWaterHistoryUseCase(waterRecordRepository)
        deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository)
        addRetroactiveWaterRecordUseCase = AddRetroactiveWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            isPremiumUserProvider = { proAccessProvider.isPro },
            cooldownManager = cooldownManager,
            ioDispatcher = Dispatchers.Unconfined
        )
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
        Dispatchers.resetMain()
        db.close()
    }

    private fun pastTimestamp(daysAgo: Long = 1, hour: Int = 12): Long {
        val date = LocalDate.now().minusDays(daysAgo)
        val zone = ZoneId.systemDefault()
        return date.atTime(LocalTime.of(hour, 0)).atZone(zone).toInstant().toEpochMilli()
    }

    private fun createViewModel(): HistoryViewModel {
        return HistoryViewModel(
            getWaterHistoryUseCase = getWaterHistoryUseCase,
            deleteWaterRecordUseCase = deleteWaterRecordUseCase,
            addRetroactiveWaterRecordUseCase = addRetroactiveWaterRecordUseCase,
            updateWaterRecordUseCase = updateWaterRecordUseCase,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            proAccessProvider = proAccessProvider,
            recordCooldownManager = cooldownManager
        )
    }

    @Test
    fun testInitialStateAndQuota() = runBlocking {
        proAccessProvider.setPro(false)
        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        assertFalse(viewModel.retroState.value.isPro)
        assertEquals(1, viewModel.retroState.value.remainingFreeQuota)
        assertEquals(YearMonth.now(), viewModel.currentMonth.value)
        assertEquals(LocalDate.now(), viewModel.selectedDate.value)
    }

    @Test
    fun testMonthNavigation() = runBlocking {
        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        val initialMonth = viewModel.currentMonth.value
        viewModel.changeMonth(1)
        assertEquals(initialMonth.plusMonths(1), viewModel.currentMonth.value)

        viewModel.changeMonth(-2)
        assertEquals(initialMonth.minusMonths(1), viewModel.currentMonth.value)
    }

    @Test
    fun testDateSelectionAndBoundaries() = runBlocking {
        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        val yesterday = LocalDate.now().minusDays(1)
        viewModel.selectDate(yesterday)
        assertEquals(yesterday, viewModel.selectedDate.value)

        // Previous day
        viewModel.selectPreviousDay()
        assertEquals(yesterday.minusDays(1), viewModel.selectedDate.value)

        // Next day
        viewModel.selectNextDay()
        assertEquals(yesterday, viewModel.selectedDate.value)

        // Cannot select future date
        val tomorrow = LocalDate.now().plusDays(1)
        viewModel.selectDate(tomorrow)
        // Should remain on yesterday (not updated to tomorrow)
        assertEquals(yesterday, viewModel.selectedDate.value)
    }

    @Test
    fun testCalendarMatrixConstruction() = runBlocking {
        // Daily goal: 1000 ml
        val profile = userProfileRepository.getUserProfile().copy(dailyGoalMl = 1000.0)
        db.userProfileDao().insertOrUpdate(profile)

        // Add 1200 ml record on yesterday (achieved)
        waterRecordRepository.insertRecord(
            amountMl = 1200.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(1)
        )

        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        val matrix = viewModel.calendarMatrix.value
        assertTrue(matrix.isNotEmpty())
        assertEquals(0, matrix.size % 7) // Full weeks

        val yesterday = LocalDate.now().minusDays(1)
        val yesterdayCell = matrix.find { it.date == yesterday }
        assertNotNull(yesterdayCell)
        assertTrue(yesterdayCell!!.isGoalReached)
        assertEquals(1200.0, yesterdayCell.effectiveHydrationMl, 0.01)
        assertEquals(1, yesterdayCell.recordCount)
    }

    @Test
    fun testMonthSummaryCalculation() = runBlocking {
        val profile = userProfileRepository.getUserProfile().copy(dailyGoalMl = 1000.0)
        db.userProfileDao().insertOrUpdate(profile)

        // Day 1: 1500 ml (goal reached)
        waterRecordRepository.insertRecord(
            amountMl = 1500.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(1)
        )
        // Day 2: 500 ml (not reached)
        waterRecordRepository.insertRecord(
            amountMl = 500.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(2)
        )

        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        val summary = viewModel.monthSummary.value
        assertEquals(1, summary.completedDays)
        assertEquals(2000.0, summary.totalIntakeMl, 0.01)
    }

    @Test
    fun testDayDetailSummary() = runBlocking {
        val profile = userProfileRepository.getUserProfile().copy(dailyGoalMl = 2000.0)
        db.userProfileDao().insertOrUpdate(profile)

        val yesterday = LocalDate.now().minusDays(1)

        // Add two records yesterday
        waterRecordRepository.insertRecord(
            amountMl = 300.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(1, 9)
        )
        waterRecordRepository.insertRecord(
            amountMl = 500.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(1, 14)
        )

        val viewModel = createViewModel()
        viewModel.selectDate(yesterday)
        testDispatcher.scheduler.advanceUntilIdle()

        val detail = viewModel.dayDetail.value
        assertEquals(yesterday, detail.date)
        assertEquals(2, detail.records.size)
        assertEquals(800.0, detail.totalIntakeMl, 0.01)
        assertEquals(800.0, detail.effectiveHydrationMl, 0.01)
        assertFalse(detail.isGoalReached)
        assertEquals(40, detail.progressPercentage) // 800 / 2000 = 40%
    }

    @Test
    fun testRecordEditingAndDeletingLifecycle() = runBlocking {
        val initialRecord = waterRecordRepository.insertRecord(
            amountMl = 250.0,
            drinkTypeId = "water",
            timestamp = pastTimestamp(1)
        )

        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        // Start editing
        viewModel.startEditing(initialRecord)
        assertEquals(initialRecord.id, viewModel.editingRecord.value?.id)

        // Update record
        var updateSuccess = false
        viewModel.updateRecord(
            recordId = initialRecord.id,
            amountMl = 500.0,
            drinkId = "water",
            timestamp = pastTimestamp(1),
            note = "更新測試",
            onSuccess = { updateSuccess = true }
        )
        testDispatcher.scheduler.advanceUntilIdle()
        assertTrue(updateSuccess)

        // Stop editing
        viewModel.stopEditing()
        assertNull(viewModel.editingRecord.value)

        // Delete record
        viewModel.deleteRecord(initialRecord.id)
        testDispatcher.scheduler.advanceUntilIdle()

        val recordsAfterDelete = waterRecordRepository.getAllRecordsSync()
        assertTrue(recordsAfterDelete.isEmpty())
    }

    @Test
    fun testAddRetroactiveRecordSuccess() = runBlocking {
        proAccessProvider.setPro(false)
        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        var successCalled = false
        viewModel.addRetroactiveRecord(
            amountMl = 250.0,
            drinkId = "water",
            timestamp = pastTimestamp(1),
            note = "補登測試",
            onSuccess = { successCalled = true }
        )
        testDispatcher.scheduler.advanceUntilIdle()

        assertTrue(successCalled)
        assertTrue(viewModel.retroState.value.isCoolingDown)
        assertFalse(viewModel.retroState.value.canAddNewRecord)
        assertTrue(viewModel.retroState.value.canWatchAdForExtraRecord)
        assertFalse(viewModel.retroState.value.showLimitAlert)
    }

    @Test
    fun testAddRetroactiveRecordCooldownAndAdUnlock() = runBlocking {
        proAccessProvider.setPro(false)
        val viewModel = createViewModel()
        testDispatcher.scheduler.advanceUntilIdle()

        // 1st log uses up quota and enters 900s cooldown
        var firstSuccess = false
        viewModel.addRetroactiveRecord(
            amountMl = 250.0,
            drinkId = "water",
            timestamp = pastTimestamp(1),
            note = null,
            onSuccess = { firstSuccess = true }
        )
        testDispatcher.scheduler.advanceUntilIdle()
        assertTrue(firstSuccess)
        assertTrue(viewModel.retroState.value.isCoolingDown)
        assertFalse(viewModel.retroState.value.canAddNewRecord)
        assertTrue(viewModel.retroState.value.canWatchAdForExtraRecord)

        // 2nd log during cooldown is blocked
        var secondSuccess = false
        viewModel.addRetroactiveRecord(
            amountMl = 350.0,
            drinkId = "water",
            timestamp = pastTimestamp(2),
            note = null,
            onSuccess = { secondSuccess = true }
        )
        testDispatcher.scheduler.advanceUntilIdle()
        assertFalse(secondSuccess)

        // User watches Rewarded Ad to unlock 1 record allowance
        val rewardGranted = viewModel.claimAdRewardForExtraRecord()
        assertTrue(rewardGranted)
        testDispatcher.scheduler.advanceUntilIdle()
        assertTrue(viewModel.retroState.value.canAddNewRecord)
        assertFalse(viewModel.retroState.value.canWatchAdForExtraRecord)
        assertEquals(1, viewModel.retroState.value.extraAdAllowance)

        // 2nd log now succeeds with bonus allowance
        var bonusSuccess = false
        viewModel.addRetroactiveRecord(
            amountMl = 350.0,
            drinkId = "water",
            timestamp = pastTimestamp(2),
            note = null,
            onSuccess = { bonusSuccess = true }
        )
        testDispatcher.scheduler.advanceUntilIdle()
        assertTrue(bonusSuccess)
        assertEquals(0, viewModel.retroState.value.extraAdAllowance)
        assertTrue(viewModel.retroState.value.isCoolingDown)
        assertFalse(viewModel.retroState.value.canAddNewRecord)
        assertFalse(viewModel.retroState.value.canWatchAdForExtraRecord)
    }
}
