package com.andy.fielddogwater.features.onboarding

import androidx.annotation.StringRes
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.calculator.HydrationCalculator
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.usecase.CompleteOnboardingUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import kotlin.math.roundToInt

enum class WeightUnit(
    val symbol: String,
    @StringRes val displayNameRes: Int
) {
    KG("kg", R.string.onb_unit_kg),
    LBS("lbs", R.string.onb_unit_lbs)
}

data class OnboardingUiState(
    val currentStep: Int = 0,
    val weightValue: Double = 60.0,
    val weightUnit: WeightUnit = WeightUnit.KG,
    val biologicalSex: String = "unspecified",
    val activityLevel: ActivityLevel = ActivityLevel.MODERATE,
    val estimatedGoalMl: Double = 2100.0,
    val isEditingGoal: Boolean = false,
    val enableNotifications: Boolean = true,
    val isCompleted: Boolean = false
) {
    val weightInKg: Double
        get() = if (weightUnit == WeightUnit.KG) weightValue else (weightValue * 0.45359237)
}

class OnboardingViewModel(
    private val completeOnboardingUseCase: CompleteOnboardingUseCase
) : ViewModel() {

    private val _uiState = MutableStateFlow(
        OnboardingUiState(
            estimatedGoalMl = HydrationCalculator.estimateDailyGoal(60.0, ActivityLevel.MODERATE)
        )
    )
    val uiState: StateFlow<OnboardingUiState> = _uiState.asStateFlow()

    fun nextStep() {
        _uiState.update { current ->
            if (current.currentStep < 3) current.copy(currentStep = current.currentStep + 1) else current
        }
    }

    fun prevStep() {
        _uiState.update { current ->
            if (current.currentStep > 0) current.copy(currentStep = current.currentStep - 1) else current
        }
    }

    fun onWeightChanged(value: Double) {
        _uiState.update { current ->
            val clamped = if (current.weightUnit == WeightUnit.KG) {
                value.coerceIn(30.0, 180.0)
            } else {
                value.coerceIn(66.0, 400.0)
            }
            val kg = if (current.weightUnit == WeightUnit.KG) clamped else (clamped * 0.45359237)
            val newGoal = HydrationCalculator.estimateDailyGoal(kg, current.activityLevel)
            current.copy(
                weightValue = clamped,
                estimatedGoalMl = if (!current.isEditingGoal) newGoal else current.estimatedGoalMl
            )
        }
    }

    fun onWeightUnitChanged(unit: WeightUnit) {
        _uiState.update { current ->
            if (current.weightUnit == unit) return@update current
            val converted = if (unit == WeightUnit.LBS) {
                (current.weightValue * 2.20462).roundToInt().toDouble()
            } else {
                (current.weightValue * 0.45359237).roundToInt().toDouble()
            }
            current.copy(
                weightUnit = unit,
                weightValue = converted
            )
        }
    }

    fun onBiologicalSexChanged(sex: String) {
        _uiState.update { it.copy(biologicalSex = sex) }
    }

    fun onActivityLevelChanged(level: ActivityLevel) {
        _uiState.update { current ->
            val newGoal = HydrationCalculator.estimateDailyGoal(current.weightInKg, level)
            current.copy(
                activityLevel = level,
                estimatedGoalMl = if (!current.isEditingGoal) newGoal else current.estimatedGoalMl
            )
        }
    }

    fun onGoalChanged(goalMl: Double) {
        val clamped = goalMl.coerceIn(1000.0, 4500.0)
        _uiState.update { it.copy(estimatedGoalMl = clamped, isEditingGoal = true) }
    }

    fun toggleEditingGoal() {
        _uiState.update { it.copy(isEditingGoal = !it.isEditingGoal) }
    }

    fun onToggleNotifications(enabled: Boolean) {
        _uiState.update { it.copy(enableNotifications = enabled) }
    }

    fun finishWithDefaultGoal(onSuccess: () -> Unit = {}) {
        viewModelScope.launch {
            completeOnboardingUseCase(
                weightKg = 60.0,
                activityLevel = ActivityLevel.MODERATE.id,
                dailyGoalMl = 2000.0
            )
            _uiState.update { it.copy(isCompleted = true) }
            onSuccess()
        }
    }

    fun submitOnboarding(onSuccess: () -> Unit = {}) {
        val state = _uiState.value
        viewModelScope.launch {
            completeOnboardingUseCase(
                weightKg = state.weightInKg,
                activityLevel = state.activityLevel.id,
                dailyGoalMl = state.estimatedGoalMl
            )
            _uiState.update { it.copy(isCompleted = true) }
            onSuccess()
        }
    }
}
