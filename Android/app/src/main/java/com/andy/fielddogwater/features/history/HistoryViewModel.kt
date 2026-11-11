package com.andy.fielddogwater.features.history

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.cooldown.RecordCooldownManager
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.data.repository.CustomDrinkRepository
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.AddRetroactiveWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.DeleteWaterRecordUseCase
import com.andy.fielddogwater.domain.usecase.GetWaterHistoryUseCase
import com.andy.fielddogwater.domain.usecase.UpdateWaterRecordUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.onStart
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch
import java.time.DayOfWeek
import java.time.Instant
import java.time.LocalDate
import java.time.YearMonth
import java.time.ZoneId
import kotlin.math.roundToInt

data class CalendarDayItem(
    val date: LocalDate,
    val dayNumber: Int,
    val isCurrentMonth: Boolean,
    val isToday: Boolean,
    val isFuture: Boolean,
    val isSelected: Boolean,
    val effectiveHydrationMl: Double,
    val goalMl: Double,
    val isGoalReached: Boolean,
    val recordCount: Int
)

data class DayDetailSummary(
    val date: LocalDate,
    val totalIntakeMl: Double,
    val effectiveHydrationMl: Double,
    val dailyGoalMl: Double,
    val isGoalReached: Boolean,
    val isToday: Boolean,
    val isFuture: Boolean,
    val records: List<WaterRecordEntity>
) {
    val progressPercentage: Int
        get() = if (dailyGoalMl > 0) ((effectiveHydrationMl / dailyGoalMl) * 100).roundToInt() else 0
}

data class MonthSummary(
    val completedDays: Int,
    val totalIntakeMl: Double,
    val currentStreak: Int
)

data class RetroactiveUiState(
    val isPro: Boolean = false,
    val remainingFreeQuota: Int = 1,
    val customDrinks: List<CustomDrinkEntity> = emptyList(),
    val isSubmitting: Boolean = false,
    val errorMessage: String? = null,
    val showLimitAlert: Boolean = false,
    val isCoolingDown: Boolean = false,
    val canAddNewRecord: Boolean = true,
    val canWatchAdForExtraRecord: Boolean = false,
    val cooldownFormatted: String = "00:00",
    val hasUsedAdBonus: Boolean = false,
    val extraAdAllowance: Int = 0
)

class HistoryViewModel(
    private val getWaterHistoryUseCase: GetWaterHistoryUseCase,
    private val deleteWaterRecordUseCase: DeleteWaterRecordUseCase,
    private val addRetroactiveWaterRecordUseCase: AddRetroactiveWaterRecordUseCase? = null,
    private val updateWaterRecordUseCase: UpdateWaterRecordUseCase? = null,
    private val userProfileRepository: UserProfileRepository? = null,
    private val customDrinkRepository: CustomDrinkRepository? = null,
    private val proAccessProvider: ProAccessProvider? = null,
    private val recordCooldownManager: RecordCooldownManager? = null
) : ViewModel() {

    val historyRecords: StateFlow<List<WaterRecordEntity>> = getWaterHistoryUseCase()
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.Eagerly,
            initialValue = emptyList()
        )

    val dailyGoalMl: StateFlow<Double> = (userProfileRepository?.getUserProfileFlow()
        ?.onStart { emit(userProfileRepository.getUserProfile()) }
        ?.map { it?.dailyGoalMl ?: 2000.0 }
        ?: MutableStateFlow(2000.0))
        .stateIn(
            scope = viewModelScope,
            started = SharingStarted.Eagerly,
            initialValue = 2000.0
        )

    private val _currentMonth = MutableStateFlow(YearMonth.now())
    val currentMonth: StateFlow<YearMonth> = _currentMonth.asStateFlow()

    private val _selectedDate = MutableStateFlow(LocalDate.now())
    val selectedDate: StateFlow<LocalDate> = _selectedDate.asStateFlow()

    private val _editingRecord = MutableStateFlow<WaterRecordEntity?>(null)
    val editingRecord: StateFlow<WaterRecordEntity?> = _editingRecord.asStateFlow()

    private val _retroState = MutableStateFlow(RetroactiveUiState())
    val retroState: StateFlow<RetroactiveUiState> = _retroState.asStateFlow()

    val calendarMatrix: StateFlow<List<CalendarDayItem>> = combine(
        _currentMonth,
        _selectedDate,
        historyRecords,
        dailyGoalMl
    ) { month, selDate, records, goal ->
        buildCalendarMatrix(month, selDate, records, goal)
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.Eagerly,
        initialValue = emptyList()
    )

    val monthSummary: StateFlow<MonthSummary> = combine(
        _currentMonth,
        historyRecords,
        dailyGoalMl
    ) { month, records, goal ->
        buildMonthSummary(month, records, goal)
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.Eagerly,
        initialValue = MonthSummary(0, 0.0, 0)
    )

    val dayDetail: StateFlow<DayDetailSummary> = combine(
        _selectedDate,
        historyRecords,
        dailyGoalMl
    ) { selDate, records, goal ->
        buildDayDetailSummary(selDate, records, goal)
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.Eagerly,
        initialValue = DayDetailSummary(LocalDate.now(), 0.0, 0.0, 2000.0, false, true, false, emptyList())
    )

    init {
        refreshQuotaAndState()
        viewModelScope.launch {
            customDrinkRepository?.allCustomDrinksFlow?.collect { customList ->
                _retroState.value = _retroState.value.copy(customDrinks = customList)
            }
        }
        recordCooldownManager?.let { cm ->
            viewModelScope.launch {
                combine(
                    cm.isCoolingDown,
                    cm.cooldownFormatted,
                    cm.hasUsedAdBonus,
                    cm.extraAdAllowance
                ) { _, _, _, _ ->
                    refreshQuotaAndState()
                }.collect()
            }
        }
    }

    fun refreshQuotaAndState() {
        val isPro = proAccessProvider?.isPro ?: false
        val isCoolingDown = recordCooldownManager?.isCoolingDown?.value ?: false
        val allowance = recordCooldownManager?.extraAdAllowance?.value ?: 0
        val hasUsedBonus = recordCooldownManager?.hasUsedAdBonus?.value ?: false
        val canAdd = if (isPro) true else if (!isCoolingDown) true else allowance > 0
        val canWatchAd = if (isPro) false else isCoolingDown && !hasUsedBonus && allowance == 0
        val formatted = recordCooldownManager?.cooldownFormatted?.value ?: "00:00"

        _retroState.value = _retroState.value.copy(
            isPro = isPro,
            remainingFreeQuota = if (isPro) Int.MAX_VALUE else (if (canAdd) 1 else 0),
            isCoolingDown = isCoolingDown,
            canAddNewRecord = canAdd,
            canWatchAdForExtraRecord = canWatchAd,
            cooldownFormatted = formatted,
            hasUsedAdBonus = hasUsedBonus,
            extraAdAllowance = allowance
        )
    }

    fun claimAdRewardForExtraRecord(): Boolean {
        val isPro = proAccessProvider?.isPro ?: false
        val success = recordCooldownManager?.claimAdRewardForExtraRecord(isPro) ?: false
        if (success) {
            refreshQuotaAndState()
        }
        return success
    }

    fun selectDate(date: LocalDate) {
        if (date.isAfter(LocalDate.now())) return
        _selectedDate.value = date
        val ym = YearMonth.from(date)
        if (_currentMonth.value != ym) {
            _currentMonth.value = ym
        }
    }

    fun changeMonth(delta: Int) {
        _currentMonth.value = _currentMonth.value.plusMonths(delta.toLong())
    }

    fun selectPreviousDay() {
        selectDate(_selectedDate.value.minusDays(1))
    }

    fun selectNextDay() {
        val next = _selectedDate.value.plusDays(1)
        if (!next.isAfter(LocalDate.now())) {
            selectDate(next)
        }
    }

    fun startEditing(record: WaterRecordEntity) {
        _editingRecord.value = record
    }

    fun stopEditing() {
        _editingRecord.value = null
    }

    fun deleteRecord(id: String) {
        viewModelScope.launch {
            deleteWaterRecordUseCase(id)
        }
    }

    fun updateRecord(
        recordId: String,
        amountMl: Double,
        drinkId: String,
        timestamp: Long,
        note: String?,
        onSuccess: () -> Unit
    ) {
        if (updateWaterRecordUseCase == null) return
        viewModelScope.launch {
            _retroState.value = _retroState.value.copy(isSubmitting = true, errorMessage = null)
            val result = updateWaterRecordUseCase(
                recordId = recordId,
                amountMl = amountMl,
                drinkId = drinkId,
                timestamp = timestamp,
                note = note
            )
            result.fold(
                onSuccess = {
                    _retroState.value = _retroState.value.copy(isSubmitting = false)
                    onSuccess()
                },
                onFailure = { error ->
                    _retroState.value = _retroState.value.copy(
                        isSubmitting = false,
                        errorMessage = error.localizedMessage
                    )
                }
            )
        }
    }

    fun addRetroactiveRecord(
        amountMl: Double,
        drinkId: String,
        timestamp: Long,
        note: String?,
        onSuccess: () -> Unit
    ) {
        if (addRetroactiveWaterRecordUseCase == null) return
        val isPro = proAccessProvider?.isPro ?: false
        if (recordCooldownManager != null && !recordCooldownManager.canAddNewRecord(isPro)) {
            _retroState.value = _retroState.value.copy(
                isSubmitting = false,
                errorMessage = "COOLDOWN_ACTIVE"
            )
            return
        }
        viewModelScope.launch {
            _retroState.value = _retroState.value.copy(isSubmitting = true, errorMessage = null)
            val result = addRetroactiveWaterRecordUseCase(
                amountMl = amountMl,
                drinkId = drinkId,
                timestamp = timestamp,
                note = note
            )
            result.fold(
                onSuccess = {
                    _retroState.value = _retroState.value.copy(isSubmitting = false)
                    refreshQuotaAndState()
                    onSuccess()
                },
                onFailure = { error ->
                    _retroState.value = _retroState.value.copy(
                        isSubmitting = false,
                        showLimitAlert = false,
                        errorMessage = error.localizedMessage
                    )
                }
            )
        }
    }

    fun dismissLimitAlert() {
        _retroState.value = _retroState.value.copy(showLimitAlert = false)
    }

    fun clearError() {
        _retroState.value = _retroState.value.copy(errorMessage = null)
    }

    companion object {
        fun buildCalendarMatrix(
            month: YearMonth,
            selectedDate: LocalDate,
            records: List<WaterRecordEntity>,
            dailyGoalMl: Double
        ): List<CalendarDayItem> {
            val zone = ZoneId.systemDefault()
            val today = LocalDate.now(zone)

            val dayTotals = mutableMapOf<LocalDate, Double>()
            val dayCounts = mutableMapOf<LocalDate, Int>()
            for (r in records) {
                val d = Instant.ofEpochMilli(r.timestamp).atZone(zone).toLocalDate()
                dayTotals[d] = (dayTotals[d] ?: 0.0) + r.hydrationAmountMl
                dayCounts[d] = (dayCounts[d] ?: 0) + 1
            }

            val items = mutableListOf<CalendarDayItem>()
            val firstDayOfMonth = month.atDay(1)
            // Sunday-based: SUNDAY = 0, MONDAY = 1, ...
            val leadingPadding = if (firstDayOfMonth.dayOfWeek == DayOfWeek.SUNDAY) 0 else firstDayOfMonth.dayOfWeek.value

            for (i in leadingPadding downTo 1) {
                val prevDate = firstDayOfMonth.minusDays(i.toLong())
                val amount = dayTotals[prevDate] ?: 0.0
                val count = dayCounts[prevDate] ?: 0
                items.add(
                    CalendarDayItem(
                        date = prevDate,
                        dayNumber = prevDate.dayOfMonth,
                        isCurrentMonth = false,
                        isToday = prevDate == today,
                        isFuture = prevDate.isAfter(today),
                        isSelected = prevDate == selectedDate,
                        effectiveHydrationMl = amount,
                        goalMl = dailyGoalMl,
                        isGoalReached = amount >= dailyGoalMl && dailyGoalMl > 0,
                        recordCount = count
                    )
                )
            }

            for (dayNum in 1..month.lengthOfMonth()) {
                val date = month.atDay(dayNum)
                val amount = dayTotals[date] ?: 0.0
                val count = dayCounts[date] ?: 0
                items.add(
                    CalendarDayItem(
                        date = date,
                        dayNumber = dayNum,
                        isCurrentMonth = true,
                        isToday = date == today,
                        isFuture = date.isAfter(today),
                        isSelected = date == selectedDate,
                        effectiveHydrationMl = amount,
                        goalMl = dailyGoalMl,
                        isGoalReached = amount >= dailyGoalMl && dailyGoalMl > 0,
                        recordCount = count
                    )
                )
            }

            val remaining = (7 - (items.size % 7)) % 7
            if (remaining > 0) {
                val lastDate = month.atDay(month.lengthOfMonth())
                for (i in 1..remaining) {
                    val nextDate = lastDate.plusDays(i.toLong())
                    val amount = dayTotals[nextDate] ?: 0.0
                    val count = dayCounts[nextDate] ?: 0
                    items.add(
                        CalendarDayItem(
                            date = nextDate,
                            dayNumber = nextDate.dayOfMonth,
                            isCurrentMonth = false,
                            isToday = nextDate == today,
                            isFuture = nextDate.isAfter(today),
                            isSelected = nextDate == selectedDate,
                            effectiveHydrationMl = amount,
                            goalMl = dailyGoalMl,
                            isGoalReached = amount >= dailyGoalMl && dailyGoalMl > 0,
                            recordCount = count
                        )
                    )
                }
            }

            return items
        }

        fun buildMonthSummary(
            month: YearMonth,
            records: List<WaterRecordEntity>,
            dailyGoalMl: Double
        ): MonthSummary {
            val zone = ZoneId.systemDefault()
            val monthRecords = records.filter {
                val d = Instant.ofEpochMilli(it.timestamp).atZone(zone).toLocalDate()
                YearMonth.from(d) == month
            }
            val totalIntake = monthRecords.sumOf { it.hydrationAmountMl }

            val dayTotals = mutableMapOf<LocalDate, Double>()
            for (r in monthRecords) {
                val d = Instant.ofEpochMilli(r.timestamp).atZone(zone).toLocalDate()
                dayTotals[d] = (dayTotals[d] ?: 0.0) + r.hydrationAmountMl
            }
            val completedDays = dayTotals.count { it.value >= dailyGoalMl && dailyGoalMl > 0 }
            val streak = calculateStreak(records, dailyGoalMl).first

            return MonthSummary(
                completedDays = completedDays,
                totalIntakeMl = totalIntake,
                currentStreak = streak
            )
        }

        fun buildDayDetailSummary(
            selectedDate: LocalDate,
            records: List<WaterRecordEntity>,
            dailyGoalMl: Double
        ): DayDetailSummary {
            val zone = ZoneId.systemDefault()
            val today = LocalDate.now(zone)
            val dayRecords = records.filter {
                Instant.ofEpochMilli(it.timestamp).atZone(zone).toLocalDate() == selectedDate
            }.sortedByDescending { it.timestamp }

            val totalIntake = dayRecords.sumOf { it.amountMl }
            val effectiveHydration = dayRecords.sumOf { it.hydrationAmountMl }
            val isGoalReached = dailyGoalMl > 0 && effectiveHydration >= dailyGoalMl

            return DayDetailSummary(
                date = selectedDate,
                totalIntakeMl = totalIntake,
                effectiveHydrationMl = effectiveHydration,
                dailyGoalMl = dailyGoalMl,
                isGoalReached = isGoalReached,
                isToday = selectedDate == today,
                isFuture = selectedDate.isAfter(today),
                records = dayRecords
            )
        }

        fun calculateStreak(records: List<WaterRecordEntity>, dailyGoal: Double): Pair<Int, Int> {
            if (records.isEmpty() || dailyGoal <= 0) return Pair(0, 0)
            val zone = ZoneId.systemDefault()
            val today = LocalDate.now(zone)

            val dayTotals = mutableMapOf<LocalDate, Double>()
            for (r in records) {
                val d = Instant.ofEpochMilli(r.timestamp).atZone(zone).toLocalDate()
                dayTotals[d] = (dayTotals[d] ?: 0.0) + r.hydrationAmountMl
            }

            var currentStreak = 0
            var checkDate = today
            val todayAmount = dayTotals[today] ?: 0.0

            if (todayAmount >= dailyGoal) {
                currentStreak++
                checkDate = checkDate.minusDays(1)
            } else {
                checkDate = checkDate.minusDays(1)
            }

            while ((dayTotals[checkDate] ?: 0.0) >= dailyGoal) {
                currentStreak++
                checkDate = checkDate.minusDays(1)
            }

            val sortedDays = dayTotals.keys.sorted()
            var longestStreak = 0
            var running = 0
            var prevDay: LocalDate? = null

            for (day in sortedDays) {
                val amount = dayTotals[day] ?: 0.0
                if (amount >= dailyGoal) {
                    if (prevDay != null && prevDay.plusDays(1) == day) {
                        running++
                    } else {
                        running = 1
                    }
                    longestStreak = maxOf(longestStreak, running)
                } else {
                    running = 0
                }
                prevDay = day
            }

            return Pair(currentStreak, maxOf(currentStreak, longestStreak))
        }
    }
}
