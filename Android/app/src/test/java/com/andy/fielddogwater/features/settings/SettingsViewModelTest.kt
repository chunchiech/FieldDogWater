package com.andy.fielddogwater.features.settings

import android.content.Context
import androidx.room.Room
import androidx.test.core.app.ApplicationProvider
import com.andy.fielddogwater.billing.FakeBillingRepository
import com.andy.fielddogwater.data.local.AppDatabase
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.AchievementRepository
import com.andy.fielddogwater.data.repository.ChallengeRepository
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.VolumeUnit
import com.andy.fielddogwater.domain.model.WeightUnit
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.ResetUserDataUseCase
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.advanceUntilIdle
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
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

@OptIn(ExperimentalCoroutinesApi::class)
@RunWith(RobolectricTestRunner::class)
@Config(manifest = Config.NONE)
class SettingsViewModelTest {

    private val testDispatcher = StandardTestDispatcher()
    private lateinit var db: AppDatabase
    private lateinit var userProfileRepository: UserProfileRepository
    private lateinit var updateDailyGoalUseCase: UpdateDailyGoalUseCase
    private lateinit var resetUserDataUseCase: ResetUserDataUseCase
    private lateinit var fakeBillingRepository: FakeBillingRepository
    private lateinit var proAccessProvider: SimpleProAccessProvider
    private lateinit var waterRecordRepository: WaterRecordRepository
    private lateinit var customDrinkRepository: CustomDrinkRepository
    private lateinit var achievementRepository: AchievementRepository
    private lateinit var challengeRepository: ChallengeRepository

    @Before
    fun setUp(): Unit = runBlocking {
        Dispatchers.setMain(testDispatcher)
        val context: Context = ApplicationProvider.getApplicationContext()
        db = Room.inMemoryDatabaseBuilder(context, AppDatabase::class.java)
            .allowMainThreadQueries()
            .build()

        val dbDispatcher = Dispatchers.Unconfined
        userProfileRepository = UserProfileRepository(db.userProfileDao(), dbDispatcher)
        waterRecordRepository = WaterRecordRepository(db.waterRecordDao(), dbDispatcher)
        customDrinkRepository = CustomDrinkRepository(db.customDrinkDao(), dbDispatcher)
        achievementRepository = AchievementRepository(db.userAchievementDao(), dbDispatcher)
        challengeRepository = ChallengeRepository(db.userChallengeProgressDao(), dbDispatcher)

        userProfileRepository.getUserProfile()

        updateDailyGoalUseCase = UpdateDailyGoalUseCase(userProfileRepository)
        resetUserDataUseCase = ResetUserDataUseCase(
            waterRecordRepository = waterRecordRepository,
            customDrinkRepository = customDrinkRepository,
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            userProfileRepository = userProfileRepository,
            database = db,
            ioDispatcher = dbDispatcher
        )

        fakeBillingRepository = FakeBillingRepository()
        proAccessProvider = SimpleProAccessProvider(initialPro = false)
    }

    @After
    fun tearDown() = runBlocking {
        Dispatchers.resetMain()
        db.close()
    }

    private fun createViewModel(): SettingsViewModel {
        return SettingsViewModel(
            userProfileRepository = userProfileRepository,
            updateDailyGoalUseCase = updateDailyGoalUseCase,
            resetUserDataUseCase = resetUserDataUseCase,
            billingRepository = fakeBillingRepository,
            proAccessProvider = proAccessProvider
        )
    }

    @Test
    fun testInitialUiState_LoadsDefaults() = runTest(testDispatcher) {
        userProfileRepository.saveUserProfile(
            UserProfileEntity(
                dailyGoalMl = 2200.0,
                weightKg = 65.0,
                activityLevel = "moderate",
                volumeUnit = "ml",
                weightUnit = "kg"
            )
        )
        val viewModel = createViewModel()
        advanceUntilIdle()

        val state = viewModel.uiState.value
        assertEquals(2200.0, state.dailyGoalMl, 0.01)
        assertEquals(65.0, state.weightKg, 0.01)
        assertEquals(ActivityLevel.MODERATE, state.activityLevel)
        assertEquals(VolumeUnit.ML, state.volumeUnit)
        assertEquals(WeightUnit.KG, state.weightUnit)
        assertFalse(state.isProUnlocked)
    }

    @Test
    fun testUpdateDailyGoal_ClampsAndPersists() = runTest(testDispatcher) {
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.updateDailyGoal(6000.0) // Above 5000 clamp
        advanceUntilIdle()
        assertEquals(5000.0, userProfileRepository.getUserProfile().dailyGoalMl, 0.01)

        viewModel.updateDailyGoal(300.0) // Below 500 clamp
        advanceUntilIdle()
        assertEquals(500.0, userProfileRepository.getUserProfile().dailyGoalMl, 0.01)
    }

    @Test
    fun testAdjustGoalBy() = runTest(testDispatcher) {
        userProfileRepository.saveUserProfile(UserProfileEntity(dailyGoalMl = 2000.0))
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.adjustGoalBy(100.0)
        advanceUntilIdle()
        assertEquals(2100.0, userProfileRepository.getUserProfile().dailyGoalMl, 0.01)

        viewModel.adjustGoalBy(-200.0)
        advanceUntilIdle()
        assertEquals(1900.0, userProfileRepository.getUserProfile().dailyGoalMl, 0.01)
    }

    @Test
    fun testUpdateVolumeUnit_UpdatesProfile() = runTest(testDispatcher) {
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.updateVolumeUnit(VolumeUnit.FL_OZ)
        advanceUntilIdle()
        assertEquals("flOz", userProfileRepository.getUserProfile().volumeUnit)
    }

    @Test
    fun testUpdateWeightUnit_UpdatesProfile() = runTest(testDispatcher) {
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.updateWeightUnit(WeightUnit.LBS)
        advanceUntilIdle()
        assertEquals("lbs", userProfileRepository.getUserProfile().weightUnit)
    }

    @Test
    fun testUpdateActivityLevel_UpdatesProfile() = runTest(testDispatcher) {
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.updateActivityLevel(ActivityLevel.VERY_ACTIVE)
        advanceUntilIdle()
        assertEquals("veryActive", userProfileRepository.getUserProfile().activityLevel)
    }

    @Test
    fun testUpdateWeightAndActivity() = runTest(testDispatcher) {
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.updateWeightAndActivity(
            weightKg = 72.0,
            weightUnit = WeightUnit.KG,
            activityLevel = ActivityLevel.VERY_ACTIVE,
            dailyGoalMl = 2880.0
        )
        advanceUntilIdle()

        val profile = userProfileRepository.getUserProfile()
        assertEquals(72.0, profile.weightKg, 0.01)
        assertEquals("kg", profile.weightUnit)
        assertEquals("veryActive", profile.activityLevel)
        assertEquals(2880.0, profile.dailyGoalMl, 0.01)
    }

    @Test
    fun testRecalculateRecommendedGoal() = runTest(testDispatcher) {
        userProfileRepository.saveUserProfile(
            UserProfileEntity(
                weightKg = 60.0,
                activityLevel = ActivityLevel.MODERATE.id
            )
        )
        val viewModel = createViewModel()
        advanceUntilIdle()

        val recommended = viewModel.recalculateRecommendedGoal()
        // 60 kg * 35 ml/kg = 2100 ml
        assertEquals(2100.0, recommended, 0.01)
    }

    @Test
    fun testFormatVolumeAndWeight() = runTest(testDispatcher) {
        // Metric
        userProfileRepository.saveUserProfile(
            UserProfileEntity(volumeUnit = "ml", weightUnit = "kg")
        )
        var viewModel = createViewModel()
        advanceUntilIdle()
        assertEquals("2000 ml", viewModel.formatVolume(2000.0))
        assertEquals("60 kg", viewModel.formatWeight(60.0))

        // Imperial
        userProfileRepository.saveUserProfile(
            UserProfileEntity(volumeUnit = "flOz", weightUnit = "lbs")
        )
        viewModel = createViewModel()
        advanceUntilIdle()
        // 2000 ml / 29.5735 = 67.627 -> 68 fl oz
        assertEquals("68 fl oz", viewModel.formatVolume(2000.0))
        // 60 kg * 2.20462 = 132.27 -> 132 lbs
        assertEquals("132 lbs", viewModel.formatWeight(60.0))
    }

    @Test
    fun testRestorePurchases_SuccessWhenProUnlocked() = runTest(testDispatcher) {
        proAccessProvider.setPro(true)
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.restorePurchases()
        advanceUntilIdle()

        assertEquals(RestoreResult.Success, viewModel.uiState.value.restoreResult)
        assertEquals(1, fakeBillingRepository.restoreCallCount)

        viewModel.clearRestoreResult()
        advanceUntilIdle()
        assertNull(viewModel.uiState.value.restoreResult)
    }

    @Test
    fun testRestorePurchases_NoPurchasesWhenFree() = runTest(testDispatcher) {
        proAccessProvider.setPro(false)
        val viewModel = createViewModel()
        advanceUntilIdle()

        viewModel.restorePurchases()
        advanceUntilIdle()

        assertEquals(RestoreResult.NoPurchases, viewModel.uiState.value.restoreResult)
    }

    @Test
    fun testResetAllData_ExecutesResetUseCase() = runTest(testDispatcher) {
        waterRecordRepository.insertRecord(
            amountMl = 300.0,
            drinkTypeId = "water",
            hydrationFactor = 1.0,
            drinkName = "水",
            timestamp = System.currentTimeMillis()
        )
        userProfileRepository.saveUserProfile(
            UserProfileEntity(
                dailyGoalMl = 3500.0,
                weightKg = 80.0
            )
        )
        val viewModel = createViewModel()
        advanceUntilIdle()
        assertEquals(1, waterRecordRepository.getAllRecordsSync().size)

        viewModel.resetAllData()
        advanceUntilIdle()

        assertEquals(0, waterRecordRepository.getAllRecordsSync().size)
        val profile = userProfileRepository.getUserProfile()
        assertEquals(2000.0, profile.dailyGoalMl, 0.01)
        assertEquals(60.0, profile.weightKg, 0.01)
    }

    @Test
    fun testVoiceSettings_UpdateAndTest() = runTest(testDispatcher) {
        val fakeVoiceManager = com.andy.fielddogwater.voice.FakeDogVoiceManager()
        val viewModel = SettingsViewModel(
            userProfileRepository = userProfileRepository,
            updateDailyGoalUseCase = updateDailyGoalUseCase,
            resetUserDataUseCase = resetUserDataUseCase,
            billingRepository = fakeBillingRepository,
            proAccessProvider = proAccessProvider,
            dogVoiceManager = fakeVoiceManager
        )
        advanceUntilIdle()

        assertTrue(viewModel.uiState.value.voiceSettings.isEnabled)

        viewModel.setVoiceEnabled(false)
        advanceUntilIdle()
        assertFalse(viewModel.uiState.value.voiceSettings.isEnabled)

        viewModel.setVoiceVolume(0.7f)
        advanceUntilIdle()
        assertEquals(0.7f, viewModel.uiState.value.voiceSettings.volume, 0.001f)

        viewModel.setVoiceSpeechRate(1.1f)
        advanceUntilIdle()
        assertEquals(1.1f, viewModel.uiState.value.voiceSettings.speechRate, 0.001f)

        viewModel.testVoice()
        advanceUntilIdle()
        assertTrue(fakeVoiceManager.spokenTexts.isNotEmpty())
    }
}
