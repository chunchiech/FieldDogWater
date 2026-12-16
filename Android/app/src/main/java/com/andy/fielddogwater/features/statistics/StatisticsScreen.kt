package com.andy.fielddogwater.features.statistics

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.IntrinsicSize
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.ListAlt
import androidx.compose.material.icons.filled.LocalFireDepartment
import androidx.compose.material.icons.filled.PieChart
import androidx.compose.material.icons.filled.ShowChart
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.res.stringResource
import com.andy.fielddogwater.R
import com.andy.fielddogwater.ui.components.CountrysideHeaderCard
import com.andy.fielddogwater.ui.components.DogThumbnailStage
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.i18n.CatalogStrings
import com.andy.fielddogwater.ui.theme.AppTheme
import kotlin.math.roundToInt

@Composable
fun StatisticsScreen(
    viewModel: StatisticsViewModel,
    onNavigateToHistory: () -> Unit = {},
    onNavigateToPremium: () -> Unit = {},
    onNavigateToAchievements: () -> Unit = {},
    onNavigateToChallenges: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    val state by viewModel.uiState.collectAsState()

    Column(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 16.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // Page title
        Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(
                text = stringResource(R.string.stats_screen_title),
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.primary
            )
            Text(
                text = stringResource(R.string.stats_screen_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }

        // 1. Today Hydration Quick Status
        TodayOverviewCard(
            effectiveMl = state.todayHydrationMl,
            goalMl = state.dailyGoalMl,
            progress = state.todayProgress
        )

        // 2. Pastoral Summary Banner
        PastoralSummaryBanner(
            state = state
        )

        // 3. Time Range Picker
        RangePickerSection(
            selectedRange = state.selectedRange,
            isProUnlocked = state.isProUnlocked,
            onSelectRange = { range ->
                if (range.premiumRequired && !state.isProUnlocked) {
                    onNavigateToPremium()
                } else {
                    viewModel.selectRange(range)
                }
            }
        )

        // 4. Quick Nav Hub
        QuickNavHub(
            onNavigateToHistory = onNavigateToHistory,
            onNavigateToAchievements = onNavigateToAchievements,
            onNavigateToChallenges = onNavigateToChallenges
        )

        // 5. Key Metrics Grid
        KeyMetricsGrid(state = state)

        // 6. Hydration Bar Chart
        HydrationChartCard(
            dailyGoalMl = state.dailyGoalMl,
            chartItems = state.chartItems
        )

        // 7. Drink Category Distribution
        DrinkDistributionCard(items = state.drinkDistribution)

        // 8. Non-Medical Disclaimer Footer
        Text(
            text = stringResource(R.string.stats_disclaimer),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.outline,
            textAlign = TextAlign.Center,
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 12.dp)
        )

        Spacer(modifier = Modifier.height(16.dp))
    }
}

@Composable
private fun TodayOverviewCard(
    effectiveMl: Double,
    goalMl: Double,
    progress: Double
) {
    val progressPct = (progress * 100).roundToInt()
    GlassCard(
        modifier = Modifier.fillMaxWidth(),
        cornerRadius = 20.dp
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                Text(
                    text = stringResource(R.string.stats_today_progress_label),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Row(
                    verticalAlignment = Alignment.Bottom,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Text(
                        text = "${effectiveMl.roundToInt()}",
                        style = MaterialTheme.typography.headlineMedium,
                        fontWeight = FontWeight.Black,
                        color = AppTheme.waterBlue
                    )
                    Text(
                        text = "/ ${goalMl.roundToInt()} ml",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.padding(bottom = 4.dp)
                    )
                }
            }

            Column(
                horizontalAlignment = Alignment.End,
                verticalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Text(
                    text = stringResource(R.string.stats_goal_completion_label),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = "$progressPct%",
                    style = MaterialTheme.typography.headlineMedium,
                    fontWeight = FontWeight.Black,
                    color = if (progress >= 1.0) AppTheme.paddyGreen else AppTheme.waterBlue
                )
            }
        }
    }
}

@Composable
private fun PastoralSummaryBanner(
    state: StatisticsUiState
) {
    GlassCard(
        modifier = Modifier.fillMaxWidth(),
        cornerRadius = 22.dp
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            DogThumbnailStage(
                dog = state.currentDog,
                mood = state.currentDogMood,
                stageSize = 82.dp,
                dogSize = 72.dp
            )

            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Text(
                        text = stringResource(R.string.stats_companion_title),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Black,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    Text(
                        text = "(${stringResource(CatalogStrings.dogNameRes(state.currentDog.id))})",
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.Bold,
                        color = AppTheme.paddyGreen,
                        modifier = Modifier
                            .defaultMinSize(minWidth = 80.dp)
                            .weight(0.5f)
                    )
                }

                Text(
                    text = stringResource(R.string.stats_period_goal_format, state.completedDays, state.totalDays),
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurface
                )

                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text(
                        text = stringResource(R.string.stats_field_vitality_format, state.fieldGrowth),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = AppTheme.paddyGreen
                    )
                    Text(
                        text = stringResource(R.string.stats_dogs_along_format, state.unlockedDogsCount, state.totalDogsCount),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = AppTheme.terracotta
                    )
                }
            }
        }
    }
}

@Composable
private fun RangePickerSection(
    selectedRange: StatsTimeRange,
    isProUnlocked: Boolean,
    onSelectRange: (StatsTimeRange) -> Unit
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        StatsTimeRange.entries.forEach { range ->
            val isSelected = selectedRange == range
            val isPro = range.premiumRequired && !isProUnlocked

            Box(
                modifier = Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(16.dp))
                    .background(
                        if (isSelected) AppTheme.waterBlue else MaterialTheme.colorScheme.surfaceVariant
                    )
                    .clickable { onSelectRange(range) }
                    .padding(vertical = 10.dp),
                contentAlignment = Alignment.Center
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Text(
                        text = stringResource(range.titleRes),
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                        color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                    )
                    if (isPro) {
                        Text(text = "👑", fontSize = 10.sp)
                    }
                }
            }
        }
    }
}

@Composable
private fun QuickNavHub(
    onNavigateToHistory: () -> Unit,
    onNavigateToAchievements: () -> Unit = {},
    onNavigateToChallenges: () -> Unit = {}
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .height(IntrinsicSize.Max),
        horizontalArrangement = Arrangement.spacedBy(10.dp)
    ) {
        // 1. History
        QuickNavTile(
            title = stringResource(R.string.stats_history_link),
            icon = Icons.Default.ListAlt,
            iconColor = AppTheme.waterBlue,
            onClick = onNavigateToHistory,
            modifier = Modifier
                .weight(1f)
                .fillMaxHeight()
        )

        // 2. Challenges
        QuickNavTile(
            title = stringResource(R.string.challenges_nav_title),
            icon = Icons.Default.EmojiEvents,
            iconColor = AppTheme.paddyGreen,
            onClick = onNavigateToChallenges,
            modifier = Modifier
                .weight(1f)
                .fillMaxHeight()
        )

        // 3. Achievements
        QuickNavTile(
            title = stringResource(R.string.achievements_nav_title),
            icon = Icons.Default.Star,
            iconColor = AppTheme.riceGold,
            onClick = onNavigateToAchievements,
            modifier = Modifier
                .weight(1f)
                .fillMaxHeight()
        )
    }
}

@Composable
private fun QuickNavTile(
    title: String,
    icon: ImageVector,
    iconColor: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    GlassCard(
        modifier = modifier.clickable { onClick() },
        cornerRadius = 14.dp,
        contentPadding = PaddingValues(horizontal = 8.dp, vertical = 12.dp)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .fillMaxHeight(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.Center
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = iconColor,
                modifier = Modifier.size(18.dp)
            )
            Spacer(modifier = Modifier.width(6.dp))
            Text(
                text = title,
                style = MaterialTheme.typography.labelMedium,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

@Composable
private fun KeyMetricsGrid(
    state: StatisticsUiState
) {
    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(IntrinsicSize.Max),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            MetricCard(
                title = stringResource(R.string.stats_avg_intake_label),
                value = "${state.avgIntakeMl.roundToInt()}",
                unit = "ml",
                icon = Icons.Default.WaterDrop,
                color = AppTheme.waterBlue,
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
            )
            MetricCard(
                title = stringResource(R.string.stats_completion_rate_label),
                value = "${state.completionRatePercent}",
                unit = "%",
                icon = Icons.Default.CheckCircle,
                color = AppTheme.freshSprout,
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
            )
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .height(IntrinsicSize.Max),
            horizontalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            MetricCard(
                title = stringResource(R.string.stats_current_streak_label),
                value = "${state.currentStreak}",
                unit = stringResource(R.string.stats_unit_days),
                icon = Icons.Default.LocalFireDepartment,
                color = Color(0xFFFF9800),
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
            )
            MetricCard(
                title = stringResource(R.string.stats_longest_streak_label),
                value = "${state.longestStreak}",
                unit = stringResource(R.string.stats_unit_days),
                icon = Icons.Default.EmojiEvents,
                color = AppTheme.riceGold,
                modifier = Modifier
                    .weight(1f)
                    .fillMaxHeight()
            )
        }

        if (state.selectedRange != StatsTimeRange.SEVEN_DAYS || state.isProUnlocked) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(IntrinsicSize.Max),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                MetricCard(
                    title = stringResource(R.string.stats_highest_day_label),
                    value = "${state.highestDayMl.roundToInt()}",
                    unit = "ml",
                    icon = Icons.Default.Star,
                    color = AppTheme.terracotta,
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                )
                MetricCard(
                    title = stringResource(R.string.stats_total_intake_label),
                    value = String.format(java.util.Locale.US, "%.1f", state.totalIntakeLitres),
                    unit = "L",
                    icon = Icons.Default.ShowChart,
                    color = AppTheme.streamCyan,
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                )
            }
        }
    }
}

@Composable
private fun MetricCard(
    title: String,
    value: String,
    unit: String,
    icon: ImageVector,
    color: Color,
    modifier: Modifier = Modifier
) {
    GlassCard(
        modifier = modifier,
        cornerRadius = 18.dp,
        contentPadding = PaddingValues(14.dp)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .fillMaxHeight(),
            verticalArrangement = Arrangement.SpaceBetween
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = color,
                    modifier = Modifier.size(16.dp)
                )
                Text(
                    text = title,
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Spacer(modifier = Modifier.height(6.dp))

            Row(
                verticalAlignment = Alignment.Bottom,
                horizontalArrangement = Arrangement.spacedBy(3.dp)
            ) {
                Text(
                    text = value,
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Black,
                    color = MaterialTheme.colorScheme.onSurface
                )
                Text(
                    text = unit,
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.SemiBold,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    modifier = Modifier.padding(bottom = 2.dp)
                )
            }
        }
    }
}

@Composable
private fun HydrationChartCard(
    dailyGoalMl: Double,
    chartItems: List<DailyHydrationChartItem>
) {
    CountrysideHeaderCard(
        title = stringResource(R.string.stats_hydration_trend_title),
        subtitle = stringResource(R.string.stats_daily_goal_format, dailyGoalMl.roundToInt()),
        icon = {
            Icon(
                imageVector = Icons.Default.ShowChart,
                contentDescription = null,
                tint = AppTheme.waterBlue,
                modifier = Modifier.size(20.dp)
            )
        }
    ) {
        if (chartItems.isEmpty()) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(140.dp),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = stringResource(R.string.stats_chart_empty),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.outline
                )
            }
        } else {
            val maxAmount = maxOf(dailyGoalMl, chartItems.maxOfOrNull { it.effectiveMl } ?: 2000.0)
            Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                // Chart Bars
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(160.dp),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.Bottom
                ) {
                    chartItems.takeLast(7).forEach { item ->
                        val ratio = if (maxAmount > 0) (item.effectiveMl / maxAmount).toFloat().coerceIn(0.05f, 1f) else 0.05f
                        Column(
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.Bottom,
                            modifier = Modifier.weight(1f)
                        ) {
                            // Value preview on top
                            if (item.effectiveMl > 0) {
                                Text(
                                    text = "${item.effectiveMl.roundToInt()}",
                                    fontSize = 9.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                                Spacer(modifier = Modifier.height(2.dp))
                            }

                            // Bar
                            Box(
                                modifier = Modifier
                                    .width(18.dp)
                                    .height((ratio * 110).dp)
                                    .clip(RoundedCornerShape(topStart = 8.dp, topEnd = 8.dp))
                                    .background(
                                        if (item.isGoalReached) AppTheme.freshSprout else AppTheme.waterBlue
                                    )
                            )

                            Spacer(modifier = Modifier.height(6.dp))

                            // Date Label
                            Text(
                                text = item.dateFormatted,
                                fontSize = 10.sp,
                                fontWeight = if (item.isGoalReached) FontWeight.Bold else FontWeight.Normal,
                                color = if (item.isGoalReached) AppTheme.paddyGreen else MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }

                // Legend
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(8.dp)
                                .clip(CircleShape)
                                .background(AppTheme.freshSprout)
                        )
                        Text(
                            text = stringResource(R.string.stats_legend_goal_days),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Box(
                            modifier = Modifier
                                .size(8.dp)
                                .clip(CircleShape)
                                .background(AppTheme.waterBlue)
                        )
                        Text(
                            text = stringResource(R.string.stats_legend_hydration_logs),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun DrinkDistributionCard(
    items: List<DrinkDistributionItem>
) {
    CountrysideHeaderCard(
        title = stringResource(R.string.stats_drink_distribution_title),
        subtitle = stringResource(R.string.stats_drink_distribution_subtitle),
        icon = {
            Icon(
                imageVector = Icons.Default.PieChart,
                contentDescription = null,
                tint = AppTheme.paddyGreen,
                modifier = Modifier.size(20.dp)
            )
        }
    ) {
        if (items.isEmpty()) {
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(60.dp),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = stringResource(R.string.stats_drink_distribution_empty),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.outline
                )
            }
        } else {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                // Stacked distribution bar
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(14.dp)
                        .clip(RoundedCornerShape(7.dp))
                ) {
                    items.forEach { item ->
                        Box(
                            modifier = Modifier
                                .weight(item.percentage.toFloat().coerceAtLeast(0.1f))
                                .fillMaxSize()
                                .background(item.color)
                        )
                    }
                }

                // Breakdown list
                items.forEach { item ->
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(10.dp)
                                    .clip(CircleShape)
                                    .background(item.color)
                            )
                            Text(
                                text = item.categoryNameRes?.let { stringResource(it) } ?: item.categoryName,
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Medium
                            )
                        }

                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text(
                                text = "${item.totalMl.roundToInt()} ml",
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = String.format(java.util.Locale.US, "%.1f%%", item.percentage),
                                style = MaterialTheme.typography.bodySmall,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                        }
                    }
                }
            }
        }
    }
}
