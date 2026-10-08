package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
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

@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class HydrationDogUnlockIntegrationTest {

    private lateinit var database: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var proAccessProvider: SimpleProAccessProvider

    private lateinit var completeDailyGoalUseCase: CompleteDailyGoalUseCase
    private lateinit var adoptEncounteredDogUseCase: AdoptEncounteredDogUseCase
    private lateinit var getDogCollectionUseCase: GetDogCollectionUseCase

    @Before
    fun setup() = runBlocking {
        val context = ApplicationProvider.getApplicationContext<Context>()
        database = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        userProfileRepository = UserProfileRepository(database.userProfileDao())
        waterRecordRepository = WaterRecordRepository(database.waterRecordDao())
        dogRepository = DogRepository(database.unlockedDogDao(), database.userProfileDao(), database.awayDogDao())
        proAccessProvider = SimpleProAccessProvider(initialPro = false)

        // Initialize default user profile
        database.userProfileDao().insertOrUpdate(
            UserProfileEntity(dailyGoalMl = 2000.0)
        )

        completeDailyGoalUseCase = CompleteDailyGoalUseCase(
            userProfileRepository,
            waterRecordRepository,
            dogRepository
        )
        adoptEncounteredDogUseCase = AdoptEncounteredDogUseCase(
            dogRepository,
            userProfileRepository
        )
        getDogCollectionUseCase = GetDogCollectionUseCase(
            dogRepository,
            proAccessProvider
        )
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
    // 1. Goal Day 判定 (<100%, =100%, >100%)
    // ==========================================

    @Test
    fun testGoalNotReachedDoesNotTriggerUnlock() = runBlocking {
        val today = LocalDate.of(2026, 10, 6)
        // Goal is 2000ml, drank 1500ml (75%)
        addWaterForDate(today, 1500.0)

        val result = completeDailyGoalUseCase(today)
        assertTrue(result is DailyGoalCompletionResult.NotReached)

        val profile = userProfileRepository.getUserProfile()
        assertNull(profile.lastCountedGoalDate)
        assertNull(profile.pendingEncounterDogId)
    }

    @Test
    fun testGoalExactlyReachedTriggersUnlockOnce() = runBlocking {
        val today = LocalDate.of(2026, 10, 6)
        // Goal is 2000ml, drank 2000ml (100%)
        addWaterForDate(today, 2000.0)

        val result = completeDailyGoalUseCase(today)
        assertTrue(result is DailyGoalCompletionResult.NewEncounter)

        val encounteredDog = (result as DailyGoalCompletionResult.NewEncounter).dog
        assertNotNull(encounteredDog)
        assertFalse(encounteredDog.isSpecialCollection)
        assertEquals("田園犬", encounteredDog.breed)

        val profile = userProfileRepository.getUserProfile()
        assertEquals(today.toString(), profile.lastCountedGoalDate)
        assertEquals(encounteredDog.id, profile.pendingEncounterDogId)
    }

    @Test
    fun testOverdrinkingOnSameDayDoesNotDuplicateUnlock() = runBlocking {
        val today = LocalDate.of(2026, 10, 6)
        // Drank 2000ml (100%)
        addWaterForDate(today, 2000.0)
        val result1 = completeDailyGoalUseCase(today)
        assertTrue(result1 is DailyGoalCompletionResult.NewEncounter)
        val dog = (result1 as DailyGoalCompletionResult.NewEncounter).dog

        // Adopt the dog
        adoptEncounteredDogUseCase(dog.id)

        // Drank more water: 2600ml (130%) on same day
        addWaterForDate(today, 600.0)
        val result2 = completeDailyGoalUseCase(today)
        assertTrue(result2 is DailyGoalCompletionResult.AlreadyCountedToday)

        // Drank even more: 4000ml (200%) on same day
        addWaterForDate(today, 1400.0)
        val result3 = completeDailyGoalUseCase(today)
        assertTrue(result3 is DailyGoalCompletionResult.AlreadyCountedToday)
    }

    // ==========================================
    // 2. 跨日判定 (Day 1 vs Day 2)
    // ==========================================

    @Test
    fun testCrossDayProgressionUnlocksSeparateDogs() = runBlocking {
        val day1 = LocalDate.of(2026, 10, 6)
        val day2 = LocalDate.of(2026, 10, 7)

        // Day 1: Reach goal & adopt
        addWaterForDate(day1, 2000.0)
        val resultDay1 = completeDailyGoalUseCase(day1)
        assertTrue(resultDay1 is DailyGoalCompletionResult.NewEncounter)
        val dogDay1 = (resultDay1 as DailyGoalCompletionResult.NewEncounter).dog
        adoptEncounteredDogUseCase(dogDay1.id)

        // Day 1 overdrinking: 150% -> No second dog
        addWaterForDate(day1, 1000.0)
        val resultDay1Over = completeDailyGoalUseCase(day1)
        assertTrue(resultDay1Over is DailyGoalCompletionResult.AlreadyCountedToday)

        // Day 2: Reach goal
        addWaterForDate(day2, 2000.0)
        val resultDay2 = completeDailyGoalUseCase(day2)
        assertTrue(resultDay2 is DailyGoalCompletionResult.NewEncounter)
        val dogDay2 = (resultDay2 as DailyGoalCompletionResult.NewEncounter).dog

        // Assert different dogs were unlocked on Day 1 and Day 2
        assertTrue(dogDay1.id != dogDay2.id)
        adoptEncounteredDogUseCase(dogDay2.id)

        // Both dogs are now unlocked
        assertTrue(dogRepository.isDogUnlockedSync(dogDay1.id))
        assertTrue(dogRepository.isDogUnlockedSync(dogDay2.id))
    }

    // ==========================================
    // 3. 候選池規則 (Corgi 絕不出現在解鎖池、不重複)
    // ==========================================

    @Test
    fun testCorgiNeverInUnlockCandidates() = runBlocking {
        val unlockedIds = dogRepository.getUnlockedDogIdsSync()
        val candidates = DogCatalog.getRemainingUnlockableDogs(unlockedIds)

        // Verify Corgi is never present in rural unlock candidates
        assertFalse(candidates.any { it.id == DogCatalog.corgiMiniatureDog.id })
        assertFalse(candidates.any { it.isSpecialCollection })

        // Attempting to adopt Corgi through encounter use case returns null
        val corgiAdopt = adoptEncounteredDogUseCase(DogCatalog.corgiMiniatureDog.id)
        assertNull(corgiAdopt)
    }

    @Test
    fun testUnlockedDogsNeverRepeatInCandidates() = runBlocking {
        var unlockedIds = dogRepository.getUnlockedDogIdsSync()
        val firstCandidate = DogCatalog.getNextEncounterDog(unlockedIds)
        assertNotNull(firstCandidate)

        // Unlock first candidate
        dogRepository.unlockDog(firstCandidate!!.id)
        unlockedIds = dogRepository.getUnlockedDogIdsSync()

        // Next candidate must not be the first candidate
        val secondCandidate = DogCatalog.getNextEncounterDog(unlockedIds)
        assertNotNull(secondCandidate)
        assertTrue(firstCandidate.id != secondCandidate!!.id)

        // Verify remaining candidates do not contain already unlocked dogs
        val remaining = DogCatalog.getRemainingUnlockableDogs(unlockedIds)
        assertFalse(remaining.any { it.id == firstCandidate.id })
    }

    // ==========================================
    // 4. 全部解鎖保護 (AllDogsUnlocked)
    // ==========================================

    @Test
    fun testAllDogsUnlockedProtection() = runBlocking {
        // Unlock all 105 rural dogs in the database
        DogCatalog.ruralDogs.forEach { dog ->
            database.unlockedDogDao().unlockDog(UnlockedDogEntity(dog.id))
        }

        val unlockedIds = dogRepository.getUnlockedDogIdsSync()
        val remaining = DogCatalog.getRemainingUnlockableDogs(unlockedIds)
        assertTrue(remaining.isEmpty())

        // Now user reaches goal today
        val today = LocalDate.of(2026, 10, 6)
        addWaterForDate(today, 2500.0)

        // Should cleanly return AllDogsUnlocked without crashing
        val result = completeDailyGoalUseCase(today)
        assertEquals(DailyGoalCompletionResult.AllDogsUnlocked, result)

        val profile = userProfileRepository.getUserProfile()
        assertEquals(today.toString(), profile.lastCountedGoalDate)
        assertNull(profile.pendingEncounterDogId)
    }

    // ==========================================
    // 5. Adopt 持久化 & PRO 隔離
    // ==========================================

    @Test
    fun testAdoptPersistenceInRoomAndSurvivesRestart() = runTest {
        val today = LocalDate.of(2026, 10, 6)
        addWaterForDate(today, 2000.0)

        val result = completeDailyGoalUseCase(today) as DailyGoalCompletionResult.NewEncounter
        val dog = result.dog

        // Adopt
        adoptEncounteredDogUseCase(dog.id)

        // Check Room DAO directly
        assertTrue(database.unlockedDogDao().isDogUnlockedSync(dog.id))

        // Simulate app restart with fresh repository instances
        val newDogRepo = DogRepository(database.unlockedDogDao(), database.userProfileDao(), database.awayDogDao())
        assertTrue(newDogRepo.isDogUnlockedSync(dog.id))
        assertEquals(dog.id, newDogRepo.getSelectedDogIdFlow().first())
    }

    @Test
    fun testProSwitchDoesNotPolluteFreeUnlockPersistence() = runTest {
        // Initially Free user: Little White is unlocked
        val initialFreeCount = database.unlockedDogDao().getAllUnlockedDogIdsSync().size

        // Activate PRO
        proAccessProvider.setPro(true)
        val proList = getDogCollectionUseCase().first()
        // PRO sees all rural dogs + corgi as unlocked
        assertTrue(proList.all { it.isUnlocked })

        // BUT Room persistence table MUST NOT be polluted with all dogs!
        val roomCountWhilePro = database.unlockedDogDao().getAllUnlockedDogIdsSync().size
        assertEquals(initialFreeCount, roomCountWhilePro)

        // Deactivate PRO
        proAccessProvider.setPro(false)
        val freeListAfter = getDogCollectionUseCase().first()
        val freeUnlockedCount = freeListAfter.count { it.isUnlocked }
        // Corgi (special free) + initial free dogs
        assertEquals(initialFreeCount + 1, freeUnlockedCount)
    }

    // ==========================================
    // 6. Crash 容錯 (Pending Encounter 恢復與清理)
    // ==========================================

    @Test
    fun testCrashRecoveryPreservesPendingEncounter() = runBlocking {
        val today = LocalDate.of(2026, 10, 6)
        addWaterForDate(today, 2000.0)

        // First invocation triggers encounter
        val result1 = completeDailyGoalUseCase(today) as DailyGoalCompletionResult.NewEncounter
        val dog = result1.dog

        // App crashes / kills without user adopting (pendingEncounterDogId is stored in DB)
        val profileBeforeAdopt = userProfileRepository.getUserProfile()
        assertEquals(dog.id, profileBeforeAdopt.pendingEncounterDogId)

        // App reopens: calling use case returns PendingEncounter with the same dog
        val result2 = completeDailyGoalUseCase(today)
        assertTrue(result2 is DailyGoalCompletionResult.PendingEncounter)
        assertEquals(dog.id, (result2 as DailyGoalCompletionResult.PendingEncounter).dog.id)

        // User now adopts
        val adoptedDog = adoptEncounteredDogUseCase(dog.id)
        assertNotNull(adoptedDog)
        assertEquals(dog.id, adoptedDog!!.id)

        // Profile pending state is cleared
        val profileAfterAdopt = userProfileRepository.getUserProfile()
        assertNull(profileAfterAdopt.pendingEncounterDogId)

        // Re-invoking use case today returns AlreadyCountedToday
        val result3 = completeDailyGoalUseCase(today)
        assertTrue(result3 is DailyGoalCompletionResult.AlreadyCountedToday)
    }

    @Test
    fun testAdoptWithoutParametersUsesPendingDogId() = runBlocking {
        val today = LocalDate.of(2026, 10, 6)
        addWaterForDate(today, 2000.0)

        val result = completeDailyGoalUseCase(today) as DailyGoalCompletionResult.NewEncounter
        val dog = result.dog

        // Call adopt without passing dogId: it should auto-resolve from pendingEncounterDogId
        val adopted = adoptEncounteredDogUseCase()
        assertNotNull(adopted)
        assertEquals(dog.id, adopted!!.id)
        assertTrue(dogRepository.isDogUnlockedSync(dog.id))

        val profile = userProfileRepository.getUserProfile()
        assertNull(profile.pendingEncounterDogId)
        assertEquals(dog.id, profile.selectedDogId)
    }
}
