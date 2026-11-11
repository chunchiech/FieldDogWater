package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.features.home.HomeViewModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import kotlinx.coroutines.runBlocking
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
import java.time.ZoneId

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class FieldAwayReturnIntegrationTest {

    private lateinit var database: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var proAccessProvider: SimpleProAccessProvider

    private lateinit var checkFieldAwayUseCase: CheckFieldAwayUseCase
    private lateinit var completeDailyGoalUseCase: CompleteDailyGoalUseCase
    private lateinit var adoptEncounteredDogUseCase: AdoptEncounteredDogUseCase
    private lateinit var getDogCollectionUseCase: GetDogCollectionUseCase
    private lateinit var selectCompanionDogUseCase: SelectCompanionDogUseCase

    @Before
    fun setup() = runBlocking {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        // Run repository DB access on an unconfined dispatcher so the asynchronous
        // Dispatchers.IO hop completes inline and runTest/advanceUntilIdle stays deterministic.
        val dbDispatcher = Dispatchers.Unconfined
        userProfileRepository = UserProfileRepository(database.userProfileDao(), dbDispatcher)
        waterRecordRepository = WaterRecordRepository(database.waterRecordDao(), dbDispatcher)
        dogRepository = DogRepository(database.unlockedDogDao(), database.userProfileDao(), database.awayDogDao(), dbDispatcher)
        proAccessProvider = SimpleProAccessProvider(initialPro = false)

        database.userProfileDao().insertOrUpdate(
            UserProfileEntity(
                dailyGoalMl = 2000.0,
                lastCountedGoalDate = "2026-10-01"
            )
        )

        checkFieldAwayUseCase = CheckFieldAwayUseCase(userProfileRepository, dogRepository)
        completeDailyGoalUseCase = CompleteDailyGoalUseCase(userProfileRepository, waterRecordRepository, dogRepository)
        adoptEncounteredDogUseCase = AdoptEncounteredDogUseCase(dogRepository, userProfileRepository)
        getDogCollectionUseCase = GetDogCollectionUseCase(dogRepository, proAccessProvider)
        selectCompanionDogUseCase = SelectCompanionDogUseCase(dogRepository, proAccessProvider)
    }

    @After
    fun tearDown() = runBlocking {
        database.close()
    }

    private fun addWaterForDate(date: LocalDate, amountMl: Double) = runBlocking {
        val zoneId = ZoneId.systemDefault()
        val timestamp = date.atTime(12, 0).atZone(zoneId).toInstant().toEpochMilli()
        waterRecordRepository.insertRecord(
            amountMl = amountMl,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            timestamp = timestamp
        )
    }

    // ==========================================
    // 1. 10-Day Rule
    // ==========================================

    @Test
    fun testNineDaysInactiveDoesNotTriggerAway() = runBlocking {
        // Unlock extra dogs so penalty is eligible
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)

        // Day 0 is 2026-10-01. Day 9 is 2026-10-10.
        val day9 = LocalDate.of(2026, 10, 10)
        val awayDogs = checkFieldAwayUseCase(day9)

        assertTrue(awayDogs.isEmpty())
        assertTrue(dogRepository.getAwayDogIdsSync().isEmpty())
    }

    @Test
    fun testTenDaysInactiveTriggersAwayOneDog() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)

        // Day 10 is 2026-10-11
        val day10 = LocalDate.of(2026, 10, 11)
        val awayDogs = checkFieldAwayUseCase(day10)

        assertEquals(1, awayDogs.size)
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // UnlockedDogEntity must NOT be deleted!
        val awayDogId = awayDogs.first().id
        assertTrue(dogRepository.isDogUnlockedSync(awayDogId))
        assertTrue(database.unlockedDogDao().isDogUnlockedSync(awayDogId))
    }

    @Test
    fun testSameTenDayWindowDoesNotRepeatAway() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)

        val day10 = LocalDate.of(2026, 10, 11)
        val firstRun = checkFieldAwayUseCase(day10)
        assertEquals(1, firstRun.size)

        // Same day second check
        val secondRun = checkFieldAwayUseCase(day10)
        assertTrue(secondRun.isEmpty())
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Later day within same 10-day window (e.g. Day 15)
        val day15 = LocalDate.of(2026, 10, 16)
        val day15Run = checkFieldAwayUseCase(day15)
        assertTrue(day15Run.isEmpty())
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)
    }

    @Test
    fun testAppRestartDoesNotRepeatAway() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)

        val day10 = LocalDate.of(2026, 10, 11)
        checkFieldAwayUseCase(day10)
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Recreate repositories and use case simulating app restart
        val newProfileRepo = UserProfileRepository(database.userProfileDao())
        val newDogRepo = DogRepository(database.unlockedDogDao(), database.userProfileDao(), database.awayDogDao())
        val newCheckUseCase = CheckFieldAwayUseCase(newProfileRepo, newDogRepo)

        val restartRun = newCheckUseCase(day10)
        assertTrue(restartRun.isEmpty())
        assertEquals(1, newDogRepo.getAwayDogIdsSync().size)
    }

    @Test
    fun testViewModelRecreationDoesNotRepeatAway() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)

        // Anchor dates relative to LocalDate.now() so HomeViewModel.init check stays within the same 10-day window
        val today = LocalDate.now()
        val pastGoalDate = today.minusDays(12)
        userProfileRepository.recordGoalCounted(pastGoalDate.toString(), null)

        val day10 = today.minusDays(2)
        checkFieldAwayUseCase(day10)
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Creating HomeViewModel triggers checkFieldAway
        val homeViewModel = HomeViewModel(
            getTodayHydrationSummaryUseCase = GetTodayHydrationSummaryUseCase(userProfileRepository, waterRecordRepository),
            addWaterRecordUseCase = AddWaterRecordUseCase(waterRecordRepository),
            deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository),
            updateDailyGoalUseCase = UpdateDailyGoalUseCase(userProfileRepository),
            completeDailyGoalUseCase = completeDailyGoalUseCase,
            adoptEncounteredDogUseCase = adoptEncounteredDogUseCase,
            getSelectedCompanionDogUseCase = GetSelectedCompanionDogUseCase(dogRepository),
            checkFieldAwayUseCase = checkFieldAwayUseCase
        )

        // Still exactly 1 away dog
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)
    }

    // ==========================================
    // 2. Multiple Windows (Day 10, 20, 30) & At Least One Active
    // ==========================================

    @Test
    fun testMultipleInactivityWindowsSequentialAway() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)
        dogRepository.unlockDog(DogCatalog.spottedDog.id)
        dogRepository.unlockDog(DogCatalog.yellowWhiteDog.id)

        // Day 10 -> Away #1
        val day10 = LocalDate.of(2026, 10, 11)
        val away1 = checkFieldAwayUseCase(day10)
        assertEquals(1, away1.size)
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Day 20 -> Away #2
        val day20 = LocalDate.of(2026, 10, 21)
        val away2 = checkFieldAwayUseCase(day20)
        assertEquals(1, away2.size)
        assertEquals(2, dogRepository.getAwayDogIdsSync().size)

        // Day 30 -> Away #3
        val day30 = LocalDate.of(2026, 10, 31)
        val away3 = checkFieldAwayUseCase(day30)
        assertEquals(1, away3.size)
        assertEquals(3, dogRepository.getAwayDogIdsSync().size)
    }

    @Test
    fun testAlwaysRetainAtLeastOneActiveNormalCompanion() = runBlocking {
        // User has exactly 2 normal dogs: Little White and Wang Chai
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        val initialNormalCount = dogRepository.getUnlockedDogIdsSync().count { it != DogCatalog.corgiMiniatureDog.id }
        assertEquals(2, initialNormalCount)

        // Day 10 -> Wang Chai goes away
        val day10 = LocalDate.of(2026, 10, 11)
        val away1 = checkFieldAwayUseCase(day10)
        assertEquals(1, away1.size)
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Day 20 -> Only Little White remains active (activeNormalDogs <= 1)
        val day20 = LocalDate.of(2026, 10, 21)
        val away2 = checkFieldAwayUseCase(day20)
        assertTrue(away2.isEmpty())
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Day 30 -> Still never penalizes the last normal dog
        val day30 = LocalDate.of(2026, 10, 31)
        val away3 = checkFieldAwayUseCase(day30)
        assertTrue(away3.isEmpty())
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Little White remains active companion
        assertFalse(dogRepository.isDogAwaySync(DogCatalog.littleWhiteDog.id))
    }

    // ==========================================
    // 3. Corgi Exemption
    // ==========================================

    @Test
    fun testCorgiNeverGoesAway() = runBlocking {
        // Direct attempt to send Corgi to away fails
        val sent = dogRepository.sendDogToAway(DogCatalog.corgiMiniatureDog.id)
        assertFalse(sent)
        assertFalse(dogRepository.isDogAwaySync(DogCatalog.corgiMiniatureDog.id))

        // Even across 50 days inactive, Corgi is never penalized
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        val day50 = LocalDate.of(2026, 11, 20)
        checkFieldAwayUseCase(day50)

        assertFalse(dogRepository.isDogAwaySync(DogCatalog.corgiMiniatureDog.id))
        assertTrue(dogRepository.isDogUnlockedSync(DogCatalog.corgiMiniatureDog.id))
    }

    @Test
    fun testOnlyCorgiAndOneNormalDogDoesNotAwayNormalDog() = runBlocking {
        // Free user only has default Little White and Corgi
        val day20 = LocalDate.of(2026, 10, 21)
        val away = checkFieldAwayUseCase(day20)
        assertTrue(away.isEmpty())
        assertFalse(dogRepository.isDogAwaySync(DogCatalog.littleWhiteDog.id))
        assertFalse(dogRepository.isDogAwaySync(DogCatalog.corgiMiniatureDog.id))
    }

    // ==========================================
    // 4. Persistence & UI Away State
    // ==========================================

    @Test
    fun testAwayPersistenceAndUnlockedDogNotDeleted() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        val day10 = LocalDate.of(2026, 10, 11)
        val away = checkFieldAwayUseCase(day10)
        val awayDog = away.first()

        // UnlockedDogEntity is intact in Room
        assertTrue(database.unlockedDogDao().isDogUnlockedSync(awayDog.id))
        assertTrue(database.awayDogDao().isDogAwaySync(awayDog.id))

        // Collection flow shows isUnlocked = true, isAway = true
        val list = kotlinx.coroutines.runBlocking { getDogCollectionUseCase().first() }
        val status = list.first { it.dog.id == awayDog.id }
        assertTrue(status.isUnlocked)
        assertTrue(status.isAway)

        // Cannot be selected as companion while away
        val selected = selectCompanionDogUseCase(awayDog.id)
        assertFalse(selected)
    }

    // ==========================================
    // 5. Return & FIFO
    // ==========================================

    @Test
    fun testNewGoalDayReturnsOneAwayDogFifo() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)
        dogRepository.unlockDog(DogCatalog.spottedDog.id)

        // Day 10 -> Away Dog A
        val day10 = LocalDate.of(2026, 10, 11)
        val away1 = checkFieldAwayUseCase(day10).first()

        // Day 20 -> Away Dog B
        val day20 = LocalDate.of(2026, 10, 21)
        val away2 = checkFieldAwayUseCase(day20).first()

        assertEquals(2, dogRepository.getAwayDogIdsSync().size)

        // New Goal Day on Day 25: 2026-10-26
        val day25 = LocalDate.of(2026, 10, 26)
        addWaterForDate(day25, 2000.0)

        val result = completeDailyGoalUseCase(day25)
        val returnedDog: Dog? = when (result) {
            is DailyGoalCompletionResult.NewEncounter -> result.returnedDog
            is DailyGoalCompletionResult.ReturnOnly -> result.returnedDog
            else -> null
        }

        assertNotNull(returnedDog)
        // FIFO: Earliest dog into away (away1) MUST return first!
        assertEquals(away1.id, returnedDog!!.id)

        // Away count reduced by 1
        val remainingAway = dogRepository.getAwayDogIdsSync()
        assertEquals(1, remainingAway.size)
        assertEquals(away2.id, remainingAway.first())

        // Returned dog is active again
        assertFalse(dogRepository.isDogAwaySync(away1.id))
    }

    // ==========================================
    // 6. Return + Unlock Sequence (Alert -> 0.3s -> Encounter)
    // ==========================================

    @Test
    fun testReturnAlertPrecedesEncounterWithThreeHundredMsDelay() = runTest {
        val testDispatcher = StandardTestDispatcher(testScheduler)
        kotlinx.coroutines.Dispatchers.setMain(testDispatcher)
        try {
            dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
            dogRepository.unlockDog(DogCatalog.littleBlackDog.id)

            // Use LocalDate.now() so HomeViewModel.init checks current date
            val today = LocalDate.now()
            val pastGoalDate = today.minusDays(12)
            userProfileRepository.recordGoalCounted(pastGoalDate.toString(), null)

            // 10-day inactivity elapsed -> Wang Chai goes away
            checkFieldAwayUseCase(today.minusDays(2))
            assertEquals(1, dogRepository.getAwayDogIdsSync().size)

            // Goal Day achieved today
            addWaterForDate(today, 2000.0)

            val homeViewModel = HomeViewModel(
                getTodayHydrationSummaryUseCase = GetTodayHydrationSummaryUseCase(userProfileRepository, waterRecordRepository),
                addWaterRecordUseCase = AddWaterRecordUseCase(waterRecordRepository),
                deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository),
                updateDailyGoalUseCase = UpdateDailyGoalUseCase(userProfileRepository),
                completeDailyGoalUseCase = completeDailyGoalUseCase,
                adoptEncounteredDogUseCase = adoptEncounteredDogUseCase,
                getSelectedCompanionDogUseCase = GetSelectedCompanionDogUseCase(dogRepository),
                checkFieldAwayUseCase = checkFieldAwayUseCase
            )

            advanceUntilIdle()

            // 1. Return Alert MUST be displayed first!
            assertNotNull(homeViewModel.returnAlertDog.value)
            // 2. Encounter dialog MUST NOT be visible yet!
            assertNull(homeViewModel.encounterDogState.value)

            // 3. User dismisses Return Alert
            homeViewModel.dismissReturnAlert()
            assertNull(homeViewModel.returnAlertDog.value)

            // Before 300ms: Encounter still not visible
            advanceTimeBy(100)
            assertNull(homeViewModel.encounterDogState.value)

            // At 300ms+: Encounter dialog appears!
            advanceTimeBy(250)
            advanceUntilIdle()
            assertNotNull(homeViewModel.encounterDogState.value)

            // Adopt newly encountered dog
            homeViewModel.adoptEncounteredDog()
            advanceUntilIdle()
            assertNull(homeViewModel.encounterDogState.value)
        } finally {
            kotlinx.coroutines.Dispatchers.resetMain()
        }
    }

    // ==========================================
    // 7. Same Day Duplicate Prevention
    // ==========================================

    @Test
    fun testSameDayOverdrinkingDoesNotReturnSecondDogOrDuplicateEncounter() = runBlocking {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.unlockDog(DogCatalog.littleBlackDog.id)
        dogRepository.unlockDog(DogCatalog.spottedDog.id)

        // Two dogs away
        dogRepository.sendDogToAway(DogCatalog.defaultYellowDog.id, timestamp = 1000L)
        dogRepository.sendDogToAway(DogCatalog.littleBlackDog.id, timestamp = 2000L)
        assertEquals(2, dogRepository.getAwayDogIdsSync().size)

        val today = LocalDate.of(2026, 10, 15)
        addWaterForDate(today, 2000.0)

        // First goal achievement today -> Returns 1 dog
        val result1 = completeDailyGoalUseCase(today)
        assertTrue(result1 is DailyGoalCompletionResult.NewEncounter)
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)

        // Adopt the newly encountered dog
        adoptEncounteredDogUseCase((result1 as DailyGoalCompletionResult.NewEncounter).dog.id)

        // Drank to 150% (3000ml) on same day
        addWaterForDate(today, 1000.0)
        val result2 = completeDailyGoalUseCase(today)
        assertEquals(DailyGoalCompletionResult.AlreadyCountedToday, result2)

        // Away count remains 1, does NOT return second dog
        assertEquals(1, dogRepository.getAwayDogIdsSync().size)
    }

    // ==========================================
    // 8. PRO Isolation
    // ==========================================

    @Test
    fun testProAccessDoesNotPolluteFreeUnlockNorBreakAwayState() = runTest {
        dogRepository.unlockDog(DogCatalog.defaultYellowDog.id)
        dogRepository.sendDogToAway(DogCatalog.defaultYellowDog.id)
        assertTrue(dogRepository.isDogAwaySync(DogCatalog.defaultYellowDog.id))

        // Activate PRO
        proAccessProvider.setPro(true)
        val proCollection = getDogCollectionUseCase().first()
        val yellowInPro = proCollection.first { it.dog.id == DogCatalog.defaultYellowDog.id }
        assertTrue(yellowInPro.isUnlocked)
        assertTrue(yellowInPro.isAway)

        // Room unlocked_dogs table count is NOT polluted
        val roomCount = database.unlockedDogDao().getAllUnlockedDogIdsSync().size
        assertEquals(2, roomCount) // Little White + Wang Chai

        // Deactivate PRO
        proAccessProvider.setPro(false)
        val freeCollection = getDogCollectionUseCase().first()
        val yellowInFree = freeCollection.first { it.dog.id == DogCatalog.defaultYellowDog.id }
        assertTrue(yellowInFree.isUnlocked)
        assertTrue(yellowInFree.isAway)
    }

    // ==========================================
    // 9. Catalog Invariants
    // ==========================================

    @Test
    fun testDogCatalogInvariants() = runBlocking {
        assertEquals(106, DogCatalog.allDogs.size)
        assertEquals(105, DogCatalog.ruralDogs.size)
        assertEquals(1, DogCatalog.specialCollectionDogs.size)
        assertFalse(DogCatalog.ruralDogs.any { it.id == DogCatalog.corgiMiniatureDog.id })
    }
}
