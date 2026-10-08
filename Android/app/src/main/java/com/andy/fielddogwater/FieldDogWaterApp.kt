package com.andy.fielddogwater

import android.app.Application
import com.andy.fielddogwater.data.local.AppDatabase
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

    val billingRepository: com.andy.fielddogwater.billing.BillingRepository by lazy {
        com.andy.fielddogwater.billing.PlayBillingRepository(this)
    }

    val proAccessProvider: ProAccessProvider by lazy {
        com.andy.fielddogwater.domain.pro.BillingProAccessProvider(billingRepository)
    }

    // Hydration UseCases
    val getUserProfileUseCase by lazy { GetUserProfileUseCase(userProfileRepository) }
    val completeOnboardingUseCase by lazy { CompleteOnboardingUseCase(userProfileRepository) }
    val updateDailyGoalUseCase by lazy { UpdateDailyGoalUseCase(userProfileRepository) }
    val addWaterRecordUseCase by lazy { AddWaterRecordUseCase(waterRecordRepository) }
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

    override fun onCreate() {
        super.onCreate()
        billingRepository.startConnection()
    }
}
