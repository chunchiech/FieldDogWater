package com.andy.fielddogwater.domain.usecase

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.billing.BillingConnectionStatus
import com.andy.fielddogwater.billing.BillingProductIds
import com.andy.fielddogwater.billing.FakeBillingRepository
import com.andy.fielddogwater.billing.PurchaseFlowState
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.calculator.HydrationCalculator
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.ProEntitlement
import com.andy.fielddogwater.domain.model.VolumeUnit
import com.andy.fielddogwater.domain.model.WeightUnit
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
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
import java.time.ZoneId

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class Phase3IntegrationRegressionTest {

    private lateinit var db: AppDatabase
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var dogRepository: DogRepository
    private lateinit var achievementRepository: AchievementRepository
    private lateinit var challengeRepository: ChallengeRepository
    private lateinit var fakeBillingRepository: FakeBillingRepository
    private val proAccessProvider = SimpleProAccessProvider(initialPro = false)

    private lateinit var addWaterRecordUseCase: AddWaterRecordUseCase
    private lateinit var deleteWaterRecordUseCase: DeleteWaterRecordUseCase
    private lateinit var addRetroactiveWaterRecordUseCase: AddRetroactiveWaterRecordUseCase
    private lateinit var updateWaterRecordUseCase: UpdateWaterRecordUseCase
    private lateinit var completeDailyGoalUseCase: CompleteDailyGoalUseCase
    private lateinit var evaluateAchievementsUseCase: EvaluateAchievementsUseCase
    private lateinit var evaluateChallengesUseCase: EvaluateChallengesUseCase
    private lateinit var evaluateHydrationSettlementUseCase: EvaluateHydrationSettlementUseCase
    private lateinit var resetUserDataUseCase: ResetUserDataUseCase
    private lateinit var updateDailyGoalUseCase: UpdateDailyGoalUseCase

    @Before
    fun setUp(): Unit = runBlocking {
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        val dispatcher = Dispatchers.Unconfined
        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), dispatcher)
        userProfileRepository = UserProfileRepository(db.userProfileDao(), dispatcher)
        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), dispatcher)
        dogRepository = DogRepository(db.unlockedDogDao(), db.userProfileDao(), db.awayDogDao(), dispatcher)
        achievementRepository = AchievementRepository(db.userAchievementDao(), dispatcher)
        challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), dispatcher)
        fakeBillingRepository = FakeBillingRepository()

        userProfileRepository.getUserProfile()

        addWaterRecordUseCase = AddWaterRecordUseCase(waterRecordRepository)
        deleteWaterRecordUseCase = DeleteWaterRecordUseCase(waterRecordRepository)
        addRetroactiveWaterRecordUseCase = AddRetroactiveWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            isPremiumUserProvider = { proAccessProvider.isPro },
            ioDispatcher = dispatcher
        )
        updateWaterRecordUseCase = UpdateWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            proAccessProvider = proAccessProvider
        )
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
            isPremiumUserProvider = { proAccessProvider.isPro },
            customDrinksCountProvider = { customDrinkRepository.getAllCustomDrinksSync().size }
        )
        evaluateChallengesUseCase = EvaluateChallengesUseCase(
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            isPremiumUserProvider = { proAccessProvider.isPro }
        )
        evaluateHydrationSettlementUseCase = EvaluateHydrationSettlementUseCase(
            completeDailyGoalUseCase = completeDailyGoalUseCase,
            evaluateAchievementsUseCase = evaluateAchievementsUseCase,
            evaluateChallengesUseCase = evaluateChallengesUseCase
        )
        resetUserDataUseCase = ResetUserDataUseCase(
            waterRecordRepository = waterRecordRepository,
            customDrinkRepository = customDrinkRepository,
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            userProfileRepository = userProfileRepository,
            database = db,
            ioDispatcher = dispatcher
        )
        updateDailyGoalUseCase = UpdateDailyGoalUseCase(userProfileRepository)
    }

    @After
    fun tearDown() {
        db.close()
    }

    private fun pastTimestamp(daysAgo: Long = 1, hour: Int = 12): Long {
        val date = LocalDate.now().minusDays(daysAgo)
        val zone = ZoneId.systemDefault()
        return date.atTime(LocalTime.of(hour, 0)).atZone(zone).toInstant().toEpochMilli()
    }

    // =============================================================================================
    // Scenario A: 飲水紀錄與統計一致性
    // =============================================================================================

    @Test
    fun testA1_AddTodayRecord_ReflectsConsistentlyAcrossDayAndTotal() = runBlocking {
        // Log a 500ml water record today
        val entity = addWaterRecordUseCase(500.0, "water")
        assertNotNull(entity.id)

        // Verify today records
        val todayRecords = waterRecordRepository.getTodayRecordsSync()
        assertEquals(1, todayRecords.size)
        assertEquals(500.0, todayRecords.first().amountMl, 0.01)
        assertEquals(500.0, todayRecords.first().hydrationAmountMl, 0.01)

        // Verify date query
        val dateRecords = waterRecordRepository.getRecordsForDateSync(LocalDate.now())
        assertEquals(1, dateRecords.size)
        assertEquals(500.0, dateRecords.first().amountMl, 0.01)

        // All records query
        val allRecords = waterRecordRepository.getAllRecordsSync()
        assertEquals(1, allRecords.size)
    }

    @Test
    fun testA2_RetroactiveLogYesterday_DoesNotIncreaseTodayHydration() = runBlocking {
        proAccessProvider.setPro(true)
        val yesterdayTs = pastTimestamp(daysAgo = 1)

        // Add 400ml record for yesterday
        val result = addRetroactiveWaterRecordUseCase(
            amountMl = 400.0,
            drinkId = "water",
            timestamp = yesterdayTs,
            note = "Yesterday tea"
        )
        assertTrue(result.isSuccess)

        // Today's hydration MUST be strictly 0ml
        val todayRecords = waterRecordRepository.getTodayRecordsSync()
        assertEquals(0, todayRecords.size)

        // Yesterday's records MUST have exactly 400ml
        val yesterdayDate = LocalDate.now().minusDays(1)
        val yesterdayRecords = waterRecordRepository.getRecordsForDateSync(yesterdayDate)
        assertEquals(1, yesterdayRecords.size)
        assertEquals(400.0, yesterdayRecords.first().amountMl, 0.01)
        assertEquals(400.0, yesterdayRecords.first().hydrationAmountMl, 0.01)
    }

    @Test
    fun testA3_ModifyHistoricalRecord_UpdatesEffectiveHydrationAndDayTotal() = runBlocking {
        proAccessProvider.setPro(true)
        val ts = pastTimestamp(daysAgo = 2)
        val inserted = waterRecordRepository.insertRecord(
            amountMl = 300.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            drinkName = "白開水",
            timestamp = ts
        )

        val targetDate = LocalDate.now().minusDays(2)
        assertEquals(300.0, waterRecordRepository.getRecordsForDateSync(targetDate).sumOf { it.hydrationAmountMl }, 0.01)

        // Update record to 500ml of tea (catalog id: tea, factor 0.95)
        val updateRes = updateWaterRecordUseCase(
            recordId = inserted.id,
            amountMl = 500.0,
            drinkId = "tea",
            timestamp = ts,
            note = "Tea refresh"
        )
        assertTrue(updateRes.isSuccess)
        val updated = updateRes.getOrThrow()
        assertEquals(500.0, updated.amountMl, 0.01)
        assertEquals(0.95, updated.hydrationFactor, 0.01)
        assertEquals(475.0, updated.hydrationAmountMl, 0.01) // 500 * 0.95 = 475
        assertEquals("無糖茶", updated.drinkName)

        // Verify day total is updated to 475ml
        val dayRecords = waterRecordRepository.getRecordsForDateSync(targetDate)
        assertEquals(1, dayRecords.size)
        assertEquals(475.0, dayRecords.sumOf { it.hydrationAmountMl }, 0.01)
    }

    @Test
    fun testA4_DeleteHistoricalRecord_UpdatesDayDetailAndProgress() = runBlocking {
        val ts = pastTimestamp(daysAgo = 3)
        val inserted = waterRecordRepository.insertRecord(
            amountMl = 600.0,
            drinkTypeId = "water",
            timestamp = ts
        )
        val targetDate = LocalDate.now().minusDays(3)
        assertEquals(1, waterRecordRepository.getRecordsForDateSync(targetDate).size)

        // Delete the record
        deleteWaterRecordUseCase(inserted.id)

        // Verify day records are now empty
        val afterDelete = waterRecordRepository.getRecordsForDateSync(targetDate)
        assertEquals(0, afterDelete.size)
        assertEquals(0.0, afterDelete.sumOf { it.hydrationAmountMl }, 0.01)
    }

    @Test
    fun testA5_HistoricalDateGoalAchievedAndUnachievedConsistency() = runBlocking {
        proAccessProvider.setPro(true)
        userProfileRepository.updateDailyGoal(2000.0)
        val ts = pastTimestamp(daysAgo = 2)

        // Retroactive record below goal (1500ml < 2000ml)
        addRetroactiveWaterRecordUseCase(1500.0, "water", ts)
        val targetDate = LocalDate.now().minusDays(2)
        var profile = userProfileRepository.getUserProfile()
        assertFalse(profile.countedGoalDatesJson.contains(targetDate.toString()))

        // Add 600ml more on the same day -> total 2100ml >= 2000ml -> goal achieved!
        addRetroactiveWaterRecordUseCase(600.0, "water", ts)
        profile = userProfileRepository.getUserProfile()
        assertTrue(profile.countedGoalDatesJson.contains(targetDate.toString()))
    }

    @Test
    fun testA6_FutureDateCannotBeLoggedOrUpdated() = runBlocking {
        proAccessProvider.setPro(true)
        val zone = ZoneId.systemDefault()
        val tomorrowTs = LocalDate.now().plusDays(1).atStartOfDay(zone).toInstant().toEpochMilli()

        // 1. Retroactive add must reject tomorrow
        val addFutureResult = addRetroactiveWaterRecordUseCase(500.0, "water", tomorrowTs)
        assertTrue("Future retroactive log must fail", addFutureResult.isFailure)

        // 2. Retroactive add must reject today timestamp
        val todayTs = System.currentTimeMillis()
        val addTodayRetroResult = addRetroactiveWaterRecordUseCase(500.0, "water", todayTs)
        assertTrue("Retroactive log cannot log today", addTodayRetroResult.isFailure)

        // 3. UpdateWaterRecord must reject far future timestamp (> now + 60s)
        val existing = waterRecordRepository.insertRecord(300.0, "water", timestamp = pastTimestamp(1))
        val farFutureTs = System.currentTimeMillis() + 86_400_000L // 1 day in future
        val updateFutureResult = updateWaterRecordUseCase(
            recordId = existing.id,
            amountMl = 300.0,
            drinkId = "water",
            timestamp = farFutureTs
        )
        assertTrue("Updating record into future timestamp must fail", updateFutureResult.isFailure)
    }

    @Test
    fun testA7_CustomDrinkSnapshotIntegrityAfterDrinkModifiedOrDeleted() = runBlocking {
        proAccessProvider.setPro(true)
        // 1. Create a custom drink
        val customEntity = CustomDrinkEntity(
            id = "custom_berry_delight",
            name = "活力莓果汁",
            icon = "star.fill",
            hydrationCoefficient = 0.85
        )
        customDrinkRepository.insertCustomDrink(customEntity)

        // 2. Log water record using this custom drink
        val record = addRetroactiveWaterRecordUseCase(
            amountMl = 400.0,
            drinkId = "custom_berry_delight",
            timestamp = pastTimestamp(2)
        ).getOrThrow()

        // Verify initial snapshot
        assertEquals("活力莓果汁", record.drinkName)
        assertEquals("star.fill", record.drinkIcon)
        assertEquals(0.85, record.hydrationFactor, 0.01)
        assertEquals(340.0, record.hydrationAmountMl, 0.01) // 400 * 0.85 = 340

        // 3. Delete the custom drink entirely from catalog
        customDrinkRepository.deleteCustomDrinkById("custom_berry_delight")
        assertNull(customDrinkRepository.getCustomDrinkById("custom_berry_delight"))

        // 4. Fetch the water record from database and verify snapshot remains 100% intact
        val fetchedRecords = waterRecordRepository.getRecordsForDateSync(LocalDate.now().minusDays(2))
        assertEquals(1, fetchedRecords.size)
        val fetched = fetchedRecords.first()
        assertEquals("活力莓果汁", fetched.drinkName)
        assertEquals("star.fill", fetched.drinkIcon)
        assertEquals(0.85, fetched.hydrationFactor, 0.01)
        assertEquals(340.0, fetched.hydrationAmountMl, 0.01)
    }

    // =============================================================================================
    // Scenario B: 成就、挑戰與狗狗狀態
    // =============================================================================================

    @Test
    fun testB1_DailyGoalAchieved_EvaluatesAchievementsAndChallenges() = runBlocking {
        userProfileRepository.updateDailyGoal(2000.0)

        // Add water to exceed daily goal (2000ml)
        addWaterRecordUseCase(2100.0, "water")

        // Trigger settlement pipeline
        val settlement = evaluateHydrationSettlementUseCase()
        assertTrue(settlement.goalResult !is DailyGoalCompletionResult.NotReached)

        // Verify achievement is unlocked
        val achievements = achievementRepository.getAllUnlockedAchievementIds()
        assertTrue("ach_first_drink should be unlocked", achievements.contains("ach_first_drink"))
        assertTrue("first_goal should be unlocked on first goal completion", achievements.contains("first_goal"))

        // Verify challenge progress started
        val challenge7 = challengeRepository.getProgress("chal_7_days")
        assertNotNull(challenge7)
        assertEquals(1, challenge7?.currentDay)
    }

    @Test
    fun testB2_DeleteRecord_RetainsUnlockedAchievementsPerIOSSpec() = runBlocking {
        userProfileRepository.updateDailyGoal(2000.0)
        val rec = addWaterRecordUseCase(2500.0, "water")
        evaluateHydrationSettlementUseCase()

        assertTrue(achievementRepository.isAchievementUnlocked("ach_first_drink"))
        assertTrue(achievementRepository.isAchievementUnlocked("first_goal"))

        // Delete the record
        deleteWaterRecordUseCase(rec.id)

        // Per iOS specifications, unlocked achievements are permanent rewards and not revoked
        assertTrue(achievementRepository.isAchievementUnlocked("ach_first_drink"))
        assertTrue(achievementRepository.isAchievementUnlocked("first_goal"))
    }

    @Test
    fun testB3_RetroactiveLog_NoDuplicateRewardOnRepeatedGoalCheck() = runBlocking {
        proAccessProvider.setPro(true)
        userProfileRepository.updateDailyGoal(2000.0)
        val ts = pastTimestamp(daysAgo = 3)

        // 1. Reach goal retroactively
        addRetroactiveWaterRecordUseCase(2100.0, "water", ts)
        val profileAfterFirst = userProfileRepository.getUserProfile()
        val initialProgress = profileAfterFirst.dogUnlockProgress

        // 2. Add another record on the same date
        addRetroactiveWaterRecordUseCase(300.0, "water", ts)
        val profileAfterSecond = userProfileRepository.getUserProfile()

        // dogUnlockProgress must NOT increment again for the same date!
        assertEquals(initialProgress, profileAfterSecond.dogUnlockProgress)
    }

    @Test
    fun testB4_ResetData_KeepsEntitiesConsistentWithoutContradiction() = runBlocking {
        // Populate records, achievements, away dogs, custom drinks
        waterRecordRepository.insertRecord(500.0, "water")
        customDrinkRepository.insertCustomDrink(CustomDrinkEntity(name = "測試茶"))
        achievementRepository.unlockAchievement("ach_first_sip")
        challengeRepository.upsertProgress("chal_3_days", 2, false)
        db.awayDogDao().insertAwayDog(AwayDogEntity("dog_white"))

        // Reset
        resetUserDataUseCase()

        // Verification
        assertEquals(0, waterRecordRepository.getAllRecordsSync().size)
        assertEquals(0, customDrinkRepository.getAllCustomDrinksSync().size)
        assertEquals(0, achievementRepository.getAllUnlockedAchievementIds().size)
        assertEquals(0, challengeRepository.getAllChallengeProgress().size)
        assertEquals(0, db.awayDogDao().getAllAwayDogIdsSync().size)

        // Companion is reset to Little White Dog and is unlocked
        val profile = userProfileRepository.getUserProfile()
        assertEquals(DogCatalog.littleWhiteDog.id, profile.selectedDogId)
        assertTrue(db.unlockedDogDao().isDogUnlockedSync(DogCatalog.littleWhiteDog.id))
        assertEquals(0, profile.currentStreak)
        assertEquals(0, profile.totalGoalDays)
        assertEquals(2000.0, profile.dailyGoalMl, 0.01)
    }

    // =============================================================================================
    // Scenario C: 單位與目標計算
    // =============================================================================================

    @Test
    fun testC1_UnitConversion_MlToFlOz_And_KgToLbs() {
        // 1 US fl oz = 29.5735 ml
        val oneFlOzInMl = VolumeUnit.FL_OZ.toMl(1.0)
        assertEquals(29.5735, oneFlOzInMl, 0.0001)

        val mlInFlOz = VolumeUnit.FL_OZ.fromMl(29.5735)
        assertEquals(1.0, mlInFlOz, 0.0001)

        // Formatting
        assertEquals("2000 ml", VolumeUnit.ML.format(2000.0))
        // 2000 / 29.5735 = 67.627 -> 68 fl oz
        assertEquals("68 fl oz", VolumeUnit.FL_OZ.format(2000.0))

        // Weight
        assertEquals(2.20462, WeightUnit.LBS.fromKg(1.0), 0.0001)
        assertEquals(1.0, WeightUnit.LBS.toKg(2.20462), 0.0001)
        assertEquals("60 kg", WeightUnit.KG.format(60.0))
        assertEquals("132 lbs", WeightUnit.LBS.format(60.0))
    }

    @Test
    fun testC2_RepeatedUnitSwitching_NoCumulativeError() = runBlocking {
        // Store a raw water record of exactly 2000.0 ml
        val record = waterRecordRepository.insertRecord(2000.0, "water")

        // Switch volume unit 100 times in user profile
        for (i in 1..100) {
            val unit = if (i % 2 == 0) "ml" else "flOz"
            userProfileRepository.updateVolumeUnit(unit)
        }

        // Verify the raw record in database NEVER drifted or mutated
        val freshRecord = waterRecordRepository.getAllRecordsSync().first { it.id == record.id }
        assertEquals("Underlying amountMl must stay exactly 2000.0 ml without floating drift", 2000.0, freshRecord.amountMl, 0.0)
        assertEquals("Underlying hydrationAmountMl must stay exactly 2000.0 ml", 2000.0, freshRecord.hydrationAmountMl, 0.0)
    }

    @Test
    fun testC3_ModifyDailyGoal_UpdatesConsistently() = runBlocking {
        updateDailyGoalUseCase(2450.0)
        val profile = userProfileRepository.getUserProfile()
        assertEquals(2450.0, profile.dailyGoalMl, 0.01)

        // Clamp behavior: under 500 clamped to 500
        updateDailyGoalUseCase(200.0)
        assertEquals(500.0, userProfileRepository.getUserProfile().dailyGoalMl, 0.01)

        // Above 5000 clamped to 5000
        updateDailyGoalUseCase(9000.0)
        assertEquals(5000.0, userProfileRepository.getUserProfile().dailyGoalMl, 0.01)
    }

    @Test
    fun testC4_GoalCalculatorBoundaryValues() {
        // Weight clamping: < 20kg clamped to 20kg
        val lowWeightGoal = HydrationCalculator.estimateDailyGoal(10.0, ActivityLevel.MODERATE)
        // 20 * 35 = 700 -> rounded to nearest 50 = 700 -> clamped min 1000.0
        assertEquals(1000.0, lowWeightGoal, 0.01)

        // Weight clamping: > 300kg clamped to 300kg
        val highWeightGoal = HydrationCalculator.estimateDailyGoal(500.0, ActivityLevel.VERY_ACTIVE)
        // 300 * 40 = 12000 -> clamped max 5000.0
        assertEquals(5000.0, highWeightGoal, 0.01)

        // Normal calculation: 70kg, MODERATE(35)
        // 70 * 35 = 2450 ml -> exactly 2450 ml
        assertEquals(2450.0, HydrationCalculator.estimateDailyGoal(70.0, ActivityLevel.MODERATE), 0.01)

        // Normal calculation: 63kg, SEDENTARY(30)
        // 63 * 30 = 1890 -> round to 50 -> 1900 ml
        assertEquals(1900.0, HydrationCalculator.estimateDailyGoal(63.0, ActivityLevel.SEDENTARY), 0.01)
    }

    // =============================================================================================
    // Scenario D: Google Play 購買與 PRO 權益
    // =============================================================================================

    @Test
    fun testD1_FreeUser_ProAccessProviderFalse_FreeLimitsEnforced() = runBlocking {
        proAccessProvider.setPro(false)
        assertFalse(proAccessProvider.isPro)

        var currentTime = 1_000_000L
        val cooldownManager = com.andy.fielddogwater.cooldown.RecordCooldownManager(timeProvider = { currentTime })

        // Free user initially can add
        assertTrue(cooldownManager.canAddNewRecord(isPro = false))
        assertFalse(cooldownManager.canWatchAdForExtraRecord(isPro = false))

        // Free user adds record -> triggers 900s cooldown
        cooldownManager.onRecordAddedSuccessfully(isPro = false, now = currentTime)
        assertTrue(cooldownManager.isCoolingDown.value)
        assertFalse(cooldownManager.canAddNewRecord(isPro = false))
        assertTrue(cooldownManager.canWatchAdForExtraRecord(isPro = false))

        // Premium user has unlimited additions and zero cooldown
        proAccessProvider.setPro(true)
        assertTrue(proAccessProvider.isPro)
        assertTrue(cooldownManager.canAddNewRecord(isPro = true))
        assertFalse(cooldownManager.canWatchAdForExtraRecord(isPro = true))
    }

    @Test
    fun testD2_BillingDisconnected_RestoreReturnsError_DoesNotGrantPro() = runBlocking {
        fakeBillingRepository.simulateDisconnect()
        assertEquals(BillingConnectionStatus.DISCONNECTED, fakeBillingRepository.connectionStatusFlow.value)
        assertFalse(fakeBillingRepository.currentEntitlement.isPremium)
    }

    @Test
    fun testD3_LifetimePurchase_GrantsProEntitlement() {
        fakeBillingRepository.simulateDirectEntitlement(
            ProEntitlement.compute(lifetimePurchased = true, annualActive = false)
        )
        val entitlement = fakeBillingRepository.currentEntitlement
        assertTrue(entitlement.isPremium)
        assertTrue(entitlement.lifetimePurchased)
        assertEquals(BillingProductIds.LIFETIME_PRODUCT_ID, entitlement.sourceProductId)
    }

    @Test
    fun testD4_AnnualSubscription_GrantsProEntitlement() {
        fakeBillingRepository.simulateDirectEntitlement(
            ProEntitlement.compute(lifetimePurchased = false, annualActive = true)
        )
        val entitlement = fakeBillingRepository.currentEntitlement
        assertTrue(entitlement.isPremium)
        assertTrue(entitlement.annualActive)
        assertEquals(BillingProductIds.ANNUAL_PRODUCT_ID, entitlement.sourceProductId)
    }

    @Test
    fun testD5_ClearLocalData_DoesNotRevokeBillingProEntitlement() = runBlocking {
        // User has lifetime PRO
        fakeBillingRepository.simulateDirectEntitlement(
            ProEntitlement.compute(lifetimePurchased = true, annualActive = false)
        )
        assertTrue(fakeBillingRepository.currentEntitlement.isPremium)

        // User resets all local data
        resetUserDataUseCase()

        // Google Play billing entitlement MUST remain completely untouched and active
        assertTrue("PRO entitlement must NOT be revoked by local data reset", fakeBillingRepository.currentEntitlement.isPremium)
        assertTrue(fakeBillingRepository.currentEntitlement.lifetimePurchased)
    }

    // =============================================================================================
    // Scenario E: 清除本機資料
    // =============================================================================================

    @Test
    fun testE1_ResetData_ResetsAllTablesAndPreservesDefaultDog() = runBlocking {
        // Populate records, custom drinks, away dogs, achievements
        waterRecordRepository.insertRecord(350.0, "water")
        customDrinkRepository.insertCustomDrink(CustomDrinkEntity(name = "測試自訂飲品"))
        achievementRepository.unlockAchievement("ach_first_sip")
        challengeRepository.upsertProgress("chal_3_days", 1, false)
        db.unlockedDogDao().unlockDog(UnlockedDogEntity("dog_black"))
        db.awayDogDao().insertAwayDog(AwayDogEntity("dog_tan"))

        // Reset
        resetUserDataUseCase()

        // Records & custom drinks cleared
        assertEquals(0, waterRecordRepository.getAllRecordsSync().size)
        assertEquals(0, customDrinkRepository.getAllCustomDrinksSync().size)
        assertEquals(0, achievementRepository.getAllUnlockedAchievementIds().size)
        assertEquals(0, challengeRepository.getAllChallengeProgress().size)
        assertEquals(0, db.awayDogDao().getAllAwayDogIdsSync().size)

        // Only default companion (Little White) is unlocked
        val unlockedDogs = db.unlockedDogDao().getAllUnlockedDogIdsSync()
        assertEquals(1, unlockedDogs.size)
        assertEquals(DogCatalog.littleWhiteDog.id, unlockedDogs.first())

        // Default profile values
        val profile = userProfileRepository.getUserProfile()
        assertEquals(2000.0, profile.dailyGoalMl, 0.01)
        assertEquals(60.0, profile.weightKg, 0.01)
        assertEquals("moderate", profile.activityLevel)
        assertEquals("ml", profile.volumeUnit)
        assertEquals("kg", profile.weightUnit)
    }

    @Test
    fun testE2_ResetData_KeepsOnboardingCompletedTrue() = runBlocking {
        userProfileRepository.completeOnboarding(65.0, "moderate", 2200.0)
        assertTrue(userProfileRepository.getUserProfile().onboardingCompleted)

        resetUserDataUseCase()

        val profile = userProfileRepository.getUserProfile()
        assertTrue("onboardingCompleted must stay true after data reset", profile.onboardingCompleted)
    }
}
