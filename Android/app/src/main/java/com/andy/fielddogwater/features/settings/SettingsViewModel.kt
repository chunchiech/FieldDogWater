package com.andy.fielddogwater.features.settings

import androidx.annotation.StringRes
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.R
import com.andy.fielddogwater.billing.BillingRepository
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import com.andy.fielddogwater.domain.calculator.HydrationCalculator
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class SettingsUiState(
    val profile: UserProfileEntity? = null,
    val dailyGoalMl: Double = 2000.0,
    val weightKg: Double = 60.0,
    val activityLevel: ActivityLevel = ActivityLevel.MODERATE,
    val isProUnlocked: Boolean = false,
    @StringRes val restoreMessageRes: Int? = null
)

class SettingsViewModel(
    private val userProfileRepository: UserProfileRepository,
    private val updateDailyGoalUseCase: UpdateDailyGoalUseCase,
    private val waterRecordRepository: WaterRecordRepository,
    private val billingRepository: BillingRepository,
    private val proAccessProvider: ProAccessProvider
) : ViewModel() {

    private val _restoreMessage = MutableStateFlow<Int?>(null)
    val restoreMessageRes: StateFlow<Int?> = _restoreMessage.asStateFlow()

    val uiState: StateFlow<SettingsUiState> = combine(
        userProfileRepository.getUserProfileFlow(),
        proAccessProvider.isProFlow,
        _restoreMessage
    ) { profile, isPro, restoreMsg ->
        val goal = profile?.dailyGoalMl ?: 2000.0
        val weight = profile?.weightKg ?: 60.0
        val actLevel = ActivityLevel.entries.firstOrNull { it.id == profile?.activityLevel } ?: ActivityLevel.MODERATE
        SettingsUiState(
            profile = profile,
            dailyGoalMl = goal,
            weightKg = weight,
            activityLevel = actLevel,
            isProUnlocked = isPro,
            restoreMessageRes = restoreMsg
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = SettingsUiState()
    )

    fun updateDailyGoal(goalMl: Double) {
        val clamped = goalMl.coerceIn(500.0, 5000.0)
        viewModelScope.launch {
            updateDailyGoalUseCase(clamped)
        }
    }

    fun adjustGoalBy(delta: Double) {
        val currentGoal = uiState.value.dailyGoalMl
        updateDailyGoal(currentGoal + delta)
    }

    fun recalculateRecommendedGoal(): Double {
        val current = uiState.value
        return HydrationCalculator.estimateDailyGoal(current.weightKg, current.activityLevel)
    }

    fun updateActivityLevel(level: ActivityLevel) {
        val current = uiState.value.profile ?: return
        viewModelScope.launch {
            userProfileRepository.saveUserProfile(current.copy(activityLevel = level.id))
        }
    }

    fun restorePurchases() {
        viewModelScope.launch {
            billingRepository.restorePurchases()
            _restoreMessage.value = R.string.settings_restore_sync_done
        }
    }

    fun clearRestoreMessage() {
        _restoreMessage.value = null
    }

    fun resetAllData() {
        viewModelScope.launch {
            waterRecordRepository.clearAll()
            val resetProfile = UserProfileEntity(
                weightKg = 60.0,
                activityLevel = ActivityLevel.MODERATE.id,
                dailyGoalMl = 2000.0,
                onboardingCompleted = true
            )
            userProfileRepository.saveUserProfile(resetProfile)
        }
    }
}
