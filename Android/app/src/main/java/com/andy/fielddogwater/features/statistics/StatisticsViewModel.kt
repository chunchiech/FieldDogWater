package com.andy.fielddogwater.features.statistics

import androidx.annotation.StringRes
import androidx.compose.ui.graphics.Color
import com.andy.fielddogwater.R
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.local.entity.WaterRecordEntity
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.DogUnlockStatus
import com.andy.fielddogwater.domain.model.HydrationSummary
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.GetDogCollectionUseCase
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.GetTodayHydrationSummaryUseCase
import com.andy.fielddogwater.domain.usecase.GetUserProfileUseCase
import com.andy.fielddogwater.domain.usecase.GetWaterHistoryUseCase
import com.andy.fielddogwater.ui.theme.AppTheme
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

enum class StatsTimeRange(@StringRes val titleRes: Int, val premiumRequired: Boolean) {
    SEVEN_DAYS(R.string.stats_range_7_days, false),
    THIRTY_DAYS(R.string.stats_range_30_days, true),
    LIFETIME(R.string.stats_range_lifetime, true)
}

data class DailyHydrationChartItem(
    val id: String,
    val date: Date,
    val dateFormatted: String,
    val effectiveMl: Double,
    val goalMl: Double,
    val isGoalReached: Boolean
)

data class DrinkDistributionItem(
    val categoryName: String,
    @StringRes val categoryNameRes: Int,
    val totalMl: Double,
    val percentage: Double,
    val color: Color
)

data class StatisticsUiState(
    val selectedRange: StatsTimeRange = StatsTimeRange.SEVEN_DAYS,
    val todayHydrationMl: Double = 0.0,
    val dailyGoalMl: Double = 2000.0,
    val todayProgress: Double = 0.0,
    val currentDog: Dog = DogCatalog.littleWhiteDog,
    val currentDogMood: DogMood = DogMood.CHEERFUL,
    val unlockedDogsCount: Int = 1,
    val totalDogsCount: Int = DogCatalog.ruralDogs.size + 1,
    val completedDays: Int = 0,
    val totalDays: Int = 7,
    val fieldGrowth: Int = 0,
    val avgIntakeMl: Double = 0.0,
    val completionRatePercent: Int = 0,
    val currentStreak: Int = 0,
    val longestStreak: Int = 0,
    val highestDayMl: Double = 0.0,
    val totalIntakeLitres: Double = 0.0,
    val chartItems: List<DailyHydrationChartItem> = emptyList(),
    val drinkDistribution: List<DrinkDistributionItem> = emptyList(),
    val isProUnlocked: Boolean = false
)

private data class HydrationBundle(
    val range: StatsTimeRange,
    val records: List<WaterRecordEntity>,
    val summary: HydrationSummary
)

private data class CompanionBundle(
    val profile: UserProfileEntity?,
    val dogs: List<DogUnlockStatus>,
    val selectedDog: Dog?,
    val isPro: Boolean
)

class StatisticsViewModel(
    private val getWaterHistoryUseCase: GetWaterHistoryUseCase,
    private val getTodayHydrationSummaryUseCase: GetTodayHydrationSummaryUseCase,
    private val getUserProfileUseCase: GetUserProfileUseCase,
    private val getDogCollectionUseCase: GetDogCollectionUseCase,
    private val getSelectedCompanionDogUseCase: GetSelectedCompanionDogUseCase,
    private val proAccessProvider: ProAccessProvider
) : ViewModel() {

    private val _selectedRange = MutableStateFlow(StatsTimeRange.SEVEN_DAYS)

    private val hydrationBundleFlow = combine(
        _selectedRange,
        getWaterHistoryUseCase(),
        getTodayHydrationSummaryUseCase()
    ) { range: StatsTimeRange, records: List<WaterRecordEntity>, summary: HydrationSummary ->
        HydrationBundle(range, records, summary)
    }

    private val companionBundleFlow = combine(
        getUserProfileUseCase(),
        getDogCollectionUseCase(),
        getSelectedCompanionDogUseCase(),
        proAccessProvider.isProFlow
    ) { profile: UserProfileEntity?, dogs: List<DogUnlockStatus>, selectedDog: Dog?, isPro: Boolean ->
        CompanionBundle(profile, dogs, selectedDog, isPro)
    }

    val uiState: StateFlow<StatisticsUiState> = combine(
        hydrationBundleFlow,
        companionBundleFlow
    ) { hydration: HydrationBundle, companion: CompanionBundle ->
        val range = hydration.range
        val records = hydration.records
        val summary = hydration.summary
        val profile = companion.profile
        val dogs = companion.dogs
        val selectedDog = companion.selectedDog
        val isPro = companion.isPro

        val dailyGoal = if (summary.dailyGoalMl > 0) summary.dailyGoalMl else (profile?.dailyGoalMl ?: 2000.0)
        val todayProgress = if (dailyGoal > 0) summary.effectiveHydrationMl / dailyGoal else 0.0
        val companionDog = selectedDog ?: dogs.firstOrNull { it.isUnlocked }?.dog ?: DogCatalog.littleWhiteDog

        val unlockedCount = dogs.count { it.isUnlocked }
        val totalCount = dogs.size

        // Calculate chart items based on range
        val chartData = calculateChartData(records, dailyGoal, range)
        val completedDaysCount = chartData.count { it.isGoalReached }
        val totalDaysCount = when (range) {
            StatsTimeRange.SEVEN_DAYS -> 7
            StatsTimeRange.THIRTY_DAYS -> 30
            StatsTimeRange.LIFETIME -> maxOf(7, chartData.size)
        }
        val growth = minOf(100, completedDaysCount * 4)

        // Metrics
        val avgIntake = if (chartData.isNotEmpty()) chartData.map { it.effectiveMl }.average() else 0.0
        val compRate = if (chartData.isNotEmpty()) (completedDaysCount * 100) / chartData.size else 0
        val streaks = calculateStreak(records, dailyGoal)
        val highestDay = chartData.maxOfOrNull { it.effectiveMl } ?: 0.0
        val totalLitres = records.sumOf { it.hydrationAmountMl } / 1000.0

        val distribution = calculateDrinkDistribution(records, range)

        val mood = when {
            todayProgress >= 1.0 -> DogMood.FULLY_HYDRATED
            todayProgress >= 0.8 -> DogMood.EXCITED
            todayProgress >= 0.6 -> DogMood.CHEERFUL
            todayProgress >= 0.4 -> DogMood.PLAYFUL
            todayProgress >= 0.2 -> DogMood.WAKING_UP
            else -> DogMood.THIRSTY
        }

        StatisticsUiState(
            selectedRange = range,
            todayHydrationMl = summary.effectiveHydrationMl,
            dailyGoalMl = dailyGoal,
            todayProgress = todayProgress,
            currentDog = companionDog,
            currentDogMood = mood,
            unlockedDogsCount = unlockedCount,
            totalDogsCount = totalCount,
            completedDays = completedDaysCount,
            totalDays = totalDaysCount,
            fieldGrowth = growth,
            avgIntakeMl = avgIntake,
            completionRatePercent = compRate,
            currentStreak = streaks.first,
            longestStreak = streaks.second,
            highestDayMl = highestDay,
            totalIntakeLitres = totalLitres,
            chartItems = chartData,
            drinkDistribution = distribution,
            isProUnlocked = isPro
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = StatisticsUiState()
    )

    fun selectRange(range: StatsTimeRange) {
        _selectedRange.value = range
    }

    private fun calculateChartData(
        records: List<WaterRecordEntity>,
        dailyGoal: Double,
        range: StatsTimeRange
    ): List<DailyHydrationChartItem> {
        val calendar = Calendar.getInstance()
        calendar.set(Calendar.HOUR_OF_DAY, 0)
        calendar.set(Calendar.MINUTE, 0)
        calendar.set(Calendar.SECOND, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        val todayStart = calendar.timeInMillis

        val dayCount = when (range) {
            StatsTimeRange.SEVEN_DAYS -> 7
            StatsTimeRange.THIRTY_DAYS -> 30
            StatsTimeRange.LIFETIME -> {
                val earliest = records.minOfOrNull { it.timestamp }
                if (earliest != null) {
                    val daysDiff = ((todayStart - earliest) / (1000 * 60 * 60 * 24)).toInt() + 1
                    daysDiff.coerceIn(7, 60)
                } else 7
            }
        }

        val dateFormat = SimpleDateFormat("MM/dd", Locale.getDefault())
        val dayStartMap = mutableMapOf<Long, Double>()

        for (r in records) {
            val recCal = Calendar.getInstance().apply {
                timeInMillis = r.timestamp
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val start = recCal.timeInMillis
            dayStartMap[start] = (dayStartMap[start] ?: 0.0) + r.hydrationAmountMl
        }

        val result = mutableListOf<DailyHydrationChartItem>()
        for (i in (dayCount - 1) downTo 0) {
            val dCal = Calendar.getInstance().apply {
                timeInMillis = todayStart
                add(Calendar.DAY_OF_YEAR, -i)
            }
            val start = dCal.timeInMillis
            val amount = dayStartMap[start] ?: 0.0
            result.add(
                DailyHydrationChartItem(
                    id = "$start",
                    date = dCal.time,
                    dateFormatted = dateFormat.format(dCal.time),
                    effectiveMl = amount,
                    goalMl = dailyGoal,
                    isGoalReached = amount >= dailyGoal
                )
            )
        }
        return result
    }

    private fun calculateStreak(records: List<WaterRecordEntity>, dailyGoal: Double): Pair<Int, Int> {
        if (records.isEmpty() || dailyGoal <= 0) return Pair(0, 0)

        val calendar = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val today = calendar.timeInMillis

        val dayTotals = mutableMapOf<Long, Double>()
        for (r in records) {
            val c = Calendar.getInstance().apply {
                timeInMillis = r.timestamp
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val s = c.timeInMillis
            dayTotals[s] = (dayTotals[s] ?: 0.0) + r.hydrationAmountMl
        }

        var currentStreak = 0
        var checkCal = Calendar.getInstance().apply { timeInMillis = today }
        val todayAmount = dayTotals[today] ?: 0.0

        if (todayAmount >= dailyGoal) {
            currentStreak++
            checkCal.add(Calendar.DAY_OF_YEAR, -1)
        } else {
            checkCal.add(Calendar.DAY_OF_YEAR, -1)
        }

        while ((dayTotals[checkCal.timeInMillis] ?: 0.0) >= dailyGoal) {
            currentStreak++
            checkCal.add(Calendar.DAY_OF_YEAR, -1)
        }

        val sortedDays = dayTotals.keys.sorted()
        var longestStreak = 0
        var running = 0
        var prevDay: Long? = null

        for (day in sortedDays) {
            val amount = dayTotals[day] ?: 0.0
            if (amount >= dailyGoal) {
                if (prevDay != null && (day - prevDay) <= 1000 * 60 * 60 * 25) {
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

    private fun calculateDrinkDistribution(
        records: List<WaterRecordEntity>,
        range: StatsTimeRange
    ): List<DrinkDistributionItem> {
        val calendar = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val today = calendar.timeInMillis
        val cutoff = when (range) {
            StatsTimeRange.SEVEN_DAYS -> today - 6L * 86400000L
            StatsTimeRange.THIRTY_DAYS -> today - 29L * 86400000L
            StatsTimeRange.LIFETIME -> 0L
        }

        val filtered = records.filter { it.timestamp >= cutoff }
        if (filtered.isEmpty()) return emptyList()

        val grandTotal = filtered.sumOf { it.amountMl }
        if (grandTotal <= 0) return emptyList()

        val categoryTotals = mutableMapOf<String, Double>()
        for (r in filtered) {
            // DrinkCatalog now requires Context for localized names, but we only need the ID here
            // Match by drink ID directly since we don't have Context in ViewModel
            val catName = if (DrinkCatalog.isValidId(r.drinkTypeId)) r.drinkTypeId else "water"
            categoryTotals[catName] = (categoryTotals[catName] ?: 0.0) + r.amountMl
        }

        val colors = listOf(
            AppTheme.waterBlue,
            AppTheme.paddyGreen,
            AppTheme.riceGold,
            AppTheme.terracotta,
            AppTheme.streamCyan,
            Color(0xFF9C27B0),
            Color(0xFFFF9800)
        )

        var colorIdx = 0
        return categoryTotals.entries.sortedByDescending { it.value }.map { entry ->
            val color = colors[colorIdx % colors.size]
            colorIdx++
            val drinkId = entry.key
            val nameRes = when (drinkId) {
                "water" -> R.string.drink_name_water
                "sparkling_water" -> R.string.drink_name_sparkling_water
                "tea" -> R.string.drink_name_tea
                "coffee" -> R.string.drink_name_coffee
                "milk" -> R.string.drink_name_milk
                "juice" -> R.string.drink_name_juice
                else -> R.string.drink_name_water
            }
            DrinkDistributionItem(
                categoryName = drinkId,
                categoryNameRes = nameRes,
                totalMl = entry.value,
                percentage = (entry.value / grandTotal) * 100.0,
                color = color
            )
        }
    }
}
