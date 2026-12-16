package com.andy.fielddogwater.features.home

import androidx.annotation.StringRes
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogInteractionManager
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
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

import com.andy.fielddogwater.cooldown.RecordCooldownManager
import com.andy.fielddogwater.domain.model.VolumeUnit
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.GetUserProfileUseCase
import com.andy.fielddogwater.domain.usecase.ManageCustomDrinksUseCase
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.WaterRecordRepository
import kotlinx.coroutines.flow.map
import java.util.Calendar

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
    private val checkFieldAwayUseCase: CheckFieldAwayUseCase,
    private val evaluateHydrationSettlementUseCase: com.andy.fielddogwater.domain.usecase.EvaluateHydrationSettlementUseCase? = null,
    private val getUserProfileUseCase: GetUserProfileUseCase? = null,
    private val proAccessProvider: ProAccessProvider? = null,
    private val waterRecordRepository: WaterRecordRepository? = null,
    private val manageCustomDrinksUseCase: ManageCustomDrinksUseCase? = null,
    private val recordCooldownManager: RecordCooldownManager? = null,
    private val achievementRepository: com.andy.fielddogwater.data.repository.AchievementRepository? = null,
    val dogVoiceManager: com.andy.fielddogwater.voice.DogVoiceManager? = null,
    val dogInteractionManager: DogInteractionManager = DogInteractionManager.getInstance()
) : ViewModel() {

    val isCoolingDownState: StateFlow<Boolean> = (recordCooldownManager?.isCoolingDown
        ?: MutableStateFlow(false))
    val remainingSecondsState: StateFlow<Int> = (recordCooldownManager?.remainingSeconds
        ?: MutableStateFlow(0))
    val cooldownFormattedState: StateFlow<String> = (recordCooldownManager?.cooldownFormatted
        ?: MutableStateFlow("00:00"))
    val hasUsedAdBonusState: StateFlow<Boolean> = (recordCooldownManager?.hasUsedAdBonus
        ?: MutableStateFlow(false))
    val extraAdAllowanceState: StateFlow<Int> = (recordCooldownManager?.extraAdAllowance
        ?: MutableStateFlow(0))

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

    val userProfileState: StateFlow<UserProfileEntity?> = (getUserProfileUseCase?.invoke()
        ?: MutableStateFlow<UserProfileEntity?>(null))
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = null
        )

    val dogUnlockProgressState: StateFlow<Int> = userProfileState
        .map { it?.dogUnlockProgress ?: 0 }
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = 0
        )

data class AchievementHint(
    @StringRes val resId: Int,
    val arg: Int? = null
)

    val nextAchievementHintState: StateFlow<AchievementHint?> = combine(
        userProfileState,
        achievementRepository?.getAllAchievementsFlow() ?: flowOf(emptyList())
    ) { profile, unlockedEntities ->
        val unlockedIds = unlockedEntities.map { it.achievementId }.toSet()
        val currentStreak = profile?.currentStreak ?: 0
        val totalGoalDays = profile?.totalGoalDays ?: 0
        for (ach in com.andy.fielddogwater.catalog.AchievementCatalog.pastoralAchievements) {
            if (!unlockedIds.contains(ach.id)) {
                return@combine when (ach.id) {
                    "first_goal" -> AchievementHint(R.string.ach_hint_first_goal)
                    "goal_7" -> AchievementHint(R.string.ach_hint_goal_7, maxOf(1, 7 - totalGoalDays))
                    "streak_3" -> AchievementHint(R.string.ach_hint_streak_3, maxOf(1, 3 - currentStreak))
                    "streak_7" -> AchievementHint(R.string.ach_hint_streak_7, maxOf(1, 7 - currentStreak))
                    "goal_30" -> AchievementHint(R.string.ach_hint_goal_30, maxOf(1, 30 - totalGoalDays))
                    "drinks_100" -> AchievementHint(R.string.ach_hint_drinks_100)
                    "collect_5" -> AchievementHint(R.string.ach_hint_collect_5)
                    "collect_10" -> AchievementHint(R.string.ach_hint_collect_10)
                    else -> null
                }
            }
        }
        null
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = null
    )

    val isProUnlockedState: StateFlow<Boolean> = (proAccessProvider?.isProFlow
        ?: MutableStateFlow(false))
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = false
        )

    val canAddNewRecordState: StateFlow<Boolean> = combine(
        isProUnlockedState,
        isCoolingDownState,
        extraAdAllowanceState
    ) { isPro, isCoolingDown, allowance ->
        if (isPro) true
        else if (!isCoolingDown) true
        else allowance > 0
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = true
    )

    val canWatchAdForExtraRecordState: StateFlow<Boolean> = combine(
        isProUnlockedState,
        isCoolingDownState,
        hasUsedAdBonusState,
        extraAdAllowanceState
    ) { isPro, isCoolingDown, hasUsedBonus, allowance ->
        !isPro && isCoolingDown && !hasUsedBonus && allowance == 0
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = false
    )

    fun claimAdRewardForExtraRecord(): Boolean {
        val isPro = proAccessProvider?.isPro ?: false
        return recordCooldownManager?.claimAdRewardForExtraRecord(isPro) ?: false
    }

    val selectedFieldIdState: StateFlow<String> = userProfileState
        .map { it?.selectedFieldId ?: "field_morning_paddy" }
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = "field_morning_paddy"
        )

    val volumeUnitState: StateFlow<VolumeUnit> = userProfileState
        .map { VolumeUnit.fromId(it?.volumeUnit ?: "ml") }
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = VolumeUnit.ML
        )

    val todayRecordsState: StateFlow<List<WaterRecordEntity>> = (waterRecordRepository?.allRecords?.map { allList ->
        val cal = Calendar.getInstance()
        cal.set(Calendar.HOUR_OF_DAY, 0)
        cal.set(Calendar.MINUTE, 0)
        cal.set(Calendar.SECOND, 0)
        cal.set(Calendar.MILLISECOND, 0)
        val startOfDay = cal.timeInMillis
        cal.add(Calendar.DAY_OF_YEAR, 1)
        val endOfDay = cal.timeInMillis

        allList.filter { it.timestamp in startOfDay until endOfDay }
            .sortedByDescending { it.timestamp }
    } ?: MutableStateFlow(emptyList()))
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = emptyList()
        )

    val customDrinksState: StateFlow<List<CustomDrinkEntity>> = (manageCustomDrinksUseCase?.allCustomDrinksFlow
        ?: flowOf(emptyList()))
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.WhileSubscribed(5000),
            initialValue = emptyList()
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
        note: String? = null,
        isQuickAdd: Boolean = true
    ) {
        val isPro = proAccessProvider?.isPro ?: false
        if (recordCooldownManager != null && !recordCooldownManager.canAddNewRecord(isPro)) {
            return
        }
        viewModelScope.launch {
            try {
                val previousSummary = summaryState.value
                val previousTotal = previousSummary.totalIntakeMl
                val goal = if (previousSummary.dailyGoalMl > 0) previousSummary.dailyGoalMl else 2000.0

                addWaterRecordUseCase(
                    amountMl = amountMl,
                    drinkTypeId = drinkTypeId,
                    hydrationFactor = hydrationFactor,
                    note = note
                )
                checkGoalCompletion()

                val newTotal = previousTotal + (amountMl * hydrationFactor)
                val isGoalJustCompleted = previousTotal < goal && newTotal >= goal
                val dogName = companionDogState.value?.name

                if (isGoalJustCompleted) {
                    dogInteractionManager.triggerGoalCelebration()
                    dogVoiceManager?.speak(com.andy.fielddogwater.voice.DogVoiceEvent.WATER_GOAL_COMPLETED, dogName)
                } else {
                    dogInteractionManager.triggerDrinkingSuccess()
                    if (isQuickAdd) {
                        dogVoiceManager?.speak(com.andy.fielddogwater.voice.DogVoiceEvent.QUICK_ADD_SUCCESS, dogName)
                    } else {
                        dogVoiceManager?.speak(com.andy.fielddogwater.voice.DogVoiceEvent.WATER_RECORDED, dogName)
                    }
                }
            } catch (e: Exception) {
                // Ignore cooldown or persistence error
            }
        }
    }

    fun onDogTapped() {
        val dogName = companionDogState.value?.name
        dogVoiceManager?.speak(com.andy.fielddogwater.voice.DogVoiceEvent.DOG_TAP, dogName)
    }

    fun playEncouragement() {
        val dogName = companionDogState.value?.name
        dogVoiceManager?.speak(com.andy.fielddogwater.voice.DogVoiceEvent.ENCOURAGEMENT, dogName)
    }

    fun onHydrationReminderTriggered() {
        dogInteractionManager.triggerGreeting()
        val dogName = companionDogState.value?.name
        dogVoiceManager?.speak(com.andy.fielddogwater.voice.DogVoiceEvent.WATER_REMINDER, dogName)
    }

    fun checkGoalCompletion() {
        viewModelScope.launch {
            val goalResult = if (evaluateHydrationSettlementUseCase != null) {
                val settlement = evaluateHydrationSettlementUseCase.invoke()
                settlement.goalResult
            } else {
                completeDailyGoalUseCase()
            }

            when (goalResult) {
                is DailyGoalCompletionResult.NewEncounter -> {
                    if (goalResult.returnedDog != null) {
                        // Return alert takes priority: show Return Alert first!
                        _returnAlertDog.value = goalResult.returnedDog
                        _pendingEncounterAfterReturn = goalResult.dog
                    } else {
                        _encounterDogState.value = goalResult.dog
                    }
                }
                is DailyGoalCompletionResult.ReturnOnly -> {
                    _returnAlertDog.value = goalResult.returnedDog
                }
                is DailyGoalCompletionResult.PendingEncounter -> {
                    _encounterDogState.value = goalResult.dog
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

    fun adoptEncounteredDog(dogToAdopt: Dog? = null) {
        viewModelScope.launch {
            val dog = dogToAdopt ?: _encounterDogState.value
            if (dog != null) {
                adoptEncounteredDogUseCase(dog.id)
                dogVoiceManager?.speak(com.andy.fielddogwater.voice.DogVoiceEvent.DOG_UNLOCKED, dog.name)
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
            checkGoalCompletion()
        }
    }

    fun setDailyGoal(goalMl: Double) {
        viewModelScope.launch {
            updateDailyGoalUseCase(goalMl)
            checkGoalCompletion()
        }
    }
}
