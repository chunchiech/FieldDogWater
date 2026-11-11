package com.andy.fielddogwater

import android.app.Application
import android.content.Context
import com.andy.fielddogwater.cooldown.RecordCooldownManager
import com.andy.fielddogwater.data.local.AppDatabase
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import com.andy.fielddogwater.data.preferences.UserPreferences
import com.andy.fielddogwater.data.repository.DogRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.pro.SimpleProAccessProvider
import com.andy.fielddogwater.domain.usecase.AddWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.AdoptEncounteredDogUseCase
import com.andy.fielddogwater.domain.usecase.CheckFieldAwayUseCase
import com.andy.fielddogwater.domain.usecase.CompleteDailyGoalUseCase
import com.andy.fielddogwater.domain.usecase.CompleteOnboardingUseCase
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetAvailableEncounterDogUseCase
import com.andy.fielddogwater.domain.usecase.GetDogCollectionUseCase
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.GetTodayHydrationSummaryUseCase
import com.andy.fielddogwater.domain.usecase.GetUserProfileUseCase
import com.andy.fielddogwater.domain.usecase.GetWaterHistoryUseCase
import com.andy.fielddogwater.domain.usecase.SelectCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.UnlockDogUseCase
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase

class FieldDogWaterApp : Application() {
    val database: AppDatabase by lazy { AppDatabase.getDatabase(this) }
    val userPreferences: UserPreferences by lazy { UserPreferences(this) }

    val userProfileRepository: UserProfileRepository by lazy {
        UserProfileRepository(database.userProfileDao())
    }

    val waterRecordRepository: WaterRecordRepository by lazy {
        WaterRecordRepository(database.waterRecordDao())
    }

    val dogRepository: DogRepository by lazy {
        DogRepository(database.unlockedDogDao(), database.userProfileDao(), database.awayDogDao())
    }

    val achievementRepository: com.andy.fielddogwater.data.repository.AchievementRepository by lazy {
        com.andy.fielddogwater.data.repository.AchievementRepository(database.userAchievementDao())
    }

    val challengeRepository: com.andy.fielddogwater.data.repository.ChallengeRepository by lazy {
        com.andy.fielddogwater.data.repository.ChallengeRepository(database.userChallengeProgressDao())
    }

    val customDrinkRepository: com.andy.fielddogwater.data.repository.CustomDrinkRepository by lazy {
        com.andy.fielddogwater.data.repository.CustomDrinkRepository(database.customDrinkDao())
    }

    val billingRepository: com.andy.fielddogwater.billing.BillingRepository by lazy {
        com.andy.fielddogwater.billing.PlayBillingRepository(this)
    }

    val adManager: com.andy.fielddogwater.ads.AdManager by lazy {
        com.andy.fielddogwater.ads.RewardedAdManager.getInstance(this)
    }

    val dogVoiceRepository: com.andy.fielddogwater.voice.DogVoiceRepository by lazy {
        com.andy.fielddogwater.voice.DogVoiceRepository(this)
    }

    val dogVoiceManager: com.andy.fielddogwater.voice.DogVoiceManager by lazy {
        com.andy.fielddogwater.voice.DefaultDogVoiceManager.getInstance(this, dogVoiceRepository)
    }

    val proAccessProvider: ProAccessProvider by lazy {
        com.andy.fielddogwater.domain.pro.BillingProAccessProvider(billingRepository)
    }

    val recordCooldownManager: RecordCooldownManager by lazy {
        RecordCooldownManager(
            prefs = getSharedPreferences(RecordCooldownManager.PREFS_NAME, Context.MODE_PRIVATE),
            coroutineScope = CoroutineScope(Dispatchers.Default)
        )
    }

    // Hydration UseCases
    val getUserProfileUseCase by lazy { GetUserProfileUseCase(userProfileRepository) }
    val completeOnboardingUseCase by lazy { CompleteOnboardingUseCase(userProfileRepository) }
    val updateDailyGoalUseCase by lazy { UpdateDailyGoalUseCase(userProfileRepository) }
    val addWaterRecordUseCase by lazy {
        AddWaterRecordUseCase(
            repository = waterRecordRepository,
            cooldownManager = recordCooldownManager,
            proAccessProvider = proAccessProvider
        )
    }
    val getTodayHydrationSummaryUseCase by lazy {
        GetTodayHydrationSummaryUseCase(userProfileRepository, waterRecordRepository)
    }
    val getWaterHistoryUseCase by lazy { GetWaterHistoryUseCase(waterRecordRepository) }
    val deleteWaterRecordUseCase by lazy { DeleteWaterRecordUseCase(waterRecordRepository) }

    // Dog UseCases
    val getDogCollectionUseCase by lazy { GetDogCollectionUseCase(dogRepository, proAccessProvider) }
    val getAvailableEncounterDogUseCase by lazy { GetAvailableEncounterDogUseCase(dogRepository) }
    val unlockDogUseCase by lazy { UnlockDogUseCase(dogRepository) }
    val selectCompanionDogUseCase by lazy { SelectCompanionDogUseCase(dogRepository, proAccessProvider) }
    val getSelectedCompanionDogUseCase by lazy { GetSelectedCompanionDogUseCase(dogRepository) }

    // Phase 3 & 4 Hydration -> Dog Unlock / Away Integration UseCases
    val completeDailyGoalUseCase by lazy {
        CompleteDailyGoalUseCase(userProfileRepository, waterRecordRepository, dogRepository)
    }
    val adoptEncounteredDogUseCase by lazy {
        AdoptEncounteredDogUseCase(dogRepository, userProfileRepository)
    }
    val checkFieldAwayUseCase by lazy {
        CheckFieldAwayUseCase(userProfileRepository, dogRepository)
    }

    // Achievements & Challenges UseCases
    val evaluateAchievementsUseCase by lazy {
        com.andy.fielddogwater.domain.usecase.EvaluateAchievementsUseCase(
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            waterRecordRepository = waterRecordRepository,
            isPremiumUserProvider = { proAccessProvider.isPro },
            customDrinksCountProvider = { customDrinkRepository.getAllCustomDrinksSync().size }
        )
    }

    val manageCustomDrinksUseCase by lazy {
        com.andy.fielddogwater.domain.usecase.ManageCustomDrinksUseCase(
            customDrinkRepository = customDrinkRepository,
            evaluateAchievementsUseCase = evaluateAchievementsUseCase,
            isPremiumUserProvider = { proAccessProvider.isPro }
        )
    }

    val addRetroactiveWaterRecordUseCase by lazy {
        com.andy.fielddogwater.domain.usecase.AddRetroactiveWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            isPremiumUserProvider = { proAccessProvider.isPro },
            cooldownManager = recordCooldownManager
        )
    }

    val updateWaterRecordUseCase by lazy {
        com.andy.fielddogwater.domain.usecase.UpdateWaterRecordUseCase(
            waterRecordRepository = waterRecordRepository,
            userProfileRepository = userProfileRepository,
            customDrinkRepository = customDrinkRepository,
            dogRepository = dogRepository,
            proAccessProvider = proAccessProvider
        )
    }

    val evaluateChallengesUseCase by lazy {
        com.andy.fielddogwater.domain.usecase.EvaluateChallengesUseCase(
            challengeRepository = challengeRepository,
            dogRepository = dogRepository,
            userProfileRepository = userProfileRepository,
            isPremiumUserProvider = { proAccessProvider.isPro }
        )
    }

    val evaluateHydrationSettlementUseCase by lazy {
        com.andy.fielddogwater.domain.usecase.EvaluateHydrationSettlementUseCase(
            completeDailyGoalUseCase = completeDailyGoalUseCase,
            evaluateAchievementsUseCase = evaluateAchievementsUseCase,
            evaluateChallengesUseCase = evaluateChallengesUseCase
        )
    }

    val resetUserDataUseCase by lazy {
        com.andy.fielddogwater.domain.usecase.ResetUserDataUseCase(
            waterRecordRepository = waterRecordRepository,
            customDrinkRepository = customDrinkRepository,
            achievementRepository = achievementRepository,
            challengeRepository = challengeRepository,
            userProfileRepository = userProfileRepository,
            database = database
        )
    }

    override fun onCreate() {
        super.onCreate()
        billingRepository.startConnection()
        dogVoiceManager.initialize()
    }
}
