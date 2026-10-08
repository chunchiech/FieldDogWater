package com.andy.fielddogwater.features.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.HydrationSummary
import com.andy.fielddogwater.domain.usecase.AddWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.AdoptEncounteredDogUseCase
import com.andy.fielddogwater.domain.usecase.CheckFieldAwayUseCase
import com.andy.fielddogwater.domain.usecase.CompleteDailyGoalUseCase
import com.andy.fielddogwater.domain.usecase.DailyGoalCompletionResult
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.GetTodayHydrationSummaryUseCase
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class HomeUiState(
    val summary: HydrationSummary = HydrationSummary(),
    val companionDog: Dog? = null,
    val returnAlertDog: Dog? = null,
    val encounterDog: Dog? = null,
    val isAllDogsUnlocked: Boolean = false,
    val isLoading: Boolean = false
)

class HomeViewModel(
    private val getTodayHydrationSummaryUseCase: GetTodayHydrationSummaryUseCase,
    private val addWaterRecordUseCase: AddWaterRecordUseCase,
    private val deleteWaterRecordUseCase: DeleteWaterRecordUseCase,
    private val updateDailyGoalUseCase: UpdateDailyGoalUseCase,
    private val completeDailyGoalUseCase: CompleteDailyGoalUseCase,
    private val adoptEncounteredDogUseCase: AdoptEncounteredDogUseCase,
    private val getSelectedCompanionDogUseCase: GetSelectedCompanionDogUseCase,
    private val checkFieldAwayUseCase: CheckFieldAwayUseCase
) : ViewModel() {

    val summaryState: StateFlow<HydrationSummary> = getTodayHydrationSummaryUseCase()
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = HydrationSummary()
        )

    val companionDogState: StateFlow<Dog?> = getSelectedCompanionDogUseCase()
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = null
        )

    private val _returnAlertDog = MutableStateFlow<Dog?>(null)
    val returnAlertDog: StateFlow<Dog?> = _returnAlertDog.asStateFlow()

    private val _encounterDogState = MutableStateFlow<Dog?>(null)
    val encounterDogState: StateFlow<Dog?> = _encounterDogState.asStateFlow()

    private var _pendingEncounterAfterReturn: Dog? = null

    private val _isAllDogsUnlockedState = MutableStateFlow(false)
    val isAllDogsUnlockedState: StateFlow<Boolean> = _isAllDogsUnlockedState.asStateFlow()

    init {
        // Check for 10-day inactivity away penalties on launch
        checkFieldAway()
        // Check goal completion and restore any pending encounters
        checkGoalCompletion()
    }

    fun checkFieldAway() {
        viewModelScope.launch {
            checkFieldAwayUseCase()
        }
    }

    fun quickAddWater(
        amountMl: Double,
        drinkTypeId: String = "water",
        hydrationFactor: Double = 1.0,
        note: String? = null
    ) {
        viewModelScope.launch {
            addWaterRecordUseCase(
                amountMl = amountMl,
                drinkTypeId = drinkTypeId,
                hydrationFactor = hydrationFactor,
                note = note
            )
            checkGoalCompletion()
        }
    }

    fun checkGoalCompletion() {
        viewModelScope.launch {
            when (val result = completeDailyGoalUseCase()) {
                is DailyGoalCompletionResult.NewEncounter -> {
                    if (result.returnedDog != null) {
                        // Return alert takes priority: show Return Alert first!
                        _returnAlertDog.value = result.returnedDog
                        _pendingEncounterAfterReturn = result.dog
                    } else {
                        _encounterDogState.value = result.dog
                    }
                }
                is DailyGoalCompletionResult.ReturnOnly -> {
                    _returnAlertDog.value = result.returnedDog
                }
                is DailyGoalCompletionResult.PendingEncounter -> {
                    _encounterDogState.value = result.dog
                }
                is DailyGoalCompletionResult.AllDogsUnlocked -> {
                    _isAllDogsUnlockedState.value = true
                }
                DailyGoalCompletionResult.AlreadyCountedToday -> {
                    // Already counted today, no duplicate encounter or return
                }
                DailyGoalCompletionResult.NotReached -> {
                    // Not reached yet
                }
            }
        }
    }

    fun dismissReturnAlert() {
        _returnAlertDog.value = null
        val pendingEncounter = _pendingEncounterAfterReturn
        if (pendingEncounter != null) {
            _pendingEncounterAfterReturn = null
            viewModelScope.launch {
                // Rule 11 & 12: Fixed sequence: dismiss -> 0.3 sec -> EncounterAdoptDialog
                delay(300)
                _encounterDogState.value = pendingEncounter
            }
        }
    }

    fun adoptEncounteredDog() {
        viewModelScope.launch {
            val dog = _encounterDogState.value
            if (dog != null) {
                adoptEncounteredDogUseCase(dog.id)
            }
            _encounterDogState.value = null
        }
    }

    fun dismissEncounterDialog() {
        _encounterDogState.value = null
    }

    fun deleteRecord(id: String) {
        viewModelScope.launch {
            deleteWaterRecordUseCase(id)
        }
    }

    fun setDailyGoal(goalMl: Double) {
        viewModelScope.launch {
            updateDailyGoalUseCase(goalMl)
        }
    }
}
