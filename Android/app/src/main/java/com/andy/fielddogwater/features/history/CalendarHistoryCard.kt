package com.andy.fielddogwater.features.history

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.ChevronLeft
import androidx.compose.material.icons.filled.ChevronRight
import androidx.compose.material.icons.filled.LocalFireDepartment
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.theme.FreshSprout
import com.andy.fielddogwater.ui.theme.PaddyGreen
import java.time.LocalDate
import java.time.YearMonth
import java.time.format.DateTimeFormatter
import java.util.Locale

@Composable
fun CalendarHistoryCard(
    currentMonth: YearMonth,
    calendarDays: List<CalendarDayItem>,
    monthSummary: MonthSummary,
    onPreviousMonth: () -> Unit,
    onNextMonth: () -> Unit,
    onSelectDate: (LocalDate) -> Unit,
    modifier: Modifier = Modifier
) {
    val monthTitle = remember(currentMonth) {
        val isEnglish = Locale.getDefault().language == "en"
        val pattern = if (isEnglish) "MMMM yyyy" else "yyyy年M月"
        val formatter = DateTimeFormatter.ofPattern(pattern, Locale.getDefault())
        currentMonth.format(formatter)
    }

    Card(
        modifier = modifier.fillMaxWidth(),
        shape = RoundedCornerShape(22.dp),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f))
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(18.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // 1. Month Navigator Header
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                IconButton(
                    onClick = onPreviousMonth,
                    modifier = Modifier
                        .size(36.dp)
                        .clip(CircleShape)
                        .background(AppTheme.waterLight.copy(alpha = 0.6f))
                ) {
                    Icon(
                        imageVector = Icons.Default.ChevronLeft,
                        contentDescription = stringResource(R.string.calendar_prev_month),
                        tint = AppTheme.waterBlue
                    )
                }

                Text(
                    text = monthTitle,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Black,
                    color = MaterialTheme.colorScheme.onSurface
                )

                IconButton(
                    onClick = onNextMonth,
                    modifier = Modifier
                        .size(36.dp)
                        .clip(CircleShape)
                        .background(AppTheme.waterLight.copy(alpha = 0.6f))
                ) {
                    Icon(
                        imageVector = Icons.Default.ChevronRight,
                        contentDescription = stringResource(R.string.calendar_next_month),
                        tint = AppTheme.waterBlue
                    )
                }
            }

            // 2. Month Summary Cards Bar
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                SummaryPill(
                    icon = Icons.Default.CheckCircle,
                    iconTint = PaddyGreen,
                    title = stringResource(R.string.calendar_summary_completed_days),
                    value = "${monthSummary.completedDays}",
                    modifier = Modifier.weight(1f)
                )

                SummaryPill(
                    icon = Icons.Default.WaterDrop,
                    iconTint = AppTheme.waterBlue,
                    title = stringResource(R.string.calendar_summary_total_intake),
                    value = String.format(Locale.getDefault(), "%.1fL", monthSummary.totalIntakeMl / 1000.0),
                    modifier = Modifier.weight(1f)
                )

                SummaryPill(
                    icon = Icons.Default.LocalFireDepartment,
                    iconTint = Color(0xFFFF9800),
                    title = stringResource(R.string.stats_current_streak_label),
                    value = "${monthSummary.currentStreak}",
                    modifier = Modifier.weight(1f)
                )
            }

            // 3. Weekdays Header
            val isEnglish = remember { Locale.getDefault().language == "en" }
            val weekdaySymbols = remember(isEnglish) {
                if (isEnglish) listOf("S", "M", "T", "W", "T", "F", "S")
                else listOf("日", "一", "二", "三", "四", "五", "六")
            }
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                weekdaySymbols.forEach { symbol ->
                    Text(
                        text = symbol,
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.outline,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.weight(1f)
                    )
                }
            }

            // 4. Calendar Grid Matrix (chunks of 7)
            val weeks = remember(calendarDays) { calendarDays.chunked(7) }
            Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                weeks.forEach { week ->
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(6.dp)
                    ) {
                        week.forEach { item ->
                            CalendarDayCell(
                                item = item,
                                onClick = { onSelectDate(item.date) },
                                modifier = Modifier.weight(1f)
                            )
                        }
                    }
                }
            }

            // 5. Calendar Legend
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.Center,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(10.dp)
                            .clip(RoundedCornerShape(3.dp))
                            .background(PaddyGreen)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = stringResource(R.string.calendar_legend_achieved),
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.outline
                    )
                }

                Spacer(modifier = Modifier.width(16.dp))

                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(10.dp)
                            .clip(RoundedCornerShape(3.dp))
                            .background(AppTheme.waterLight)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = stringResource(R.string.calendar_legend_drank),
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.outline
                    )
                }

                Spacer(modifier = Modifier.width(16.dp))

                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(10.dp)
                            .border(1.5.dp, AppTheme.waterBlue, RoundedCornerShape(3.dp))
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = stringResource(R.string.main_tab_today),
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.outline
                    )
                }
            }
        }
    }
}

@Composable
private fun SummaryPill(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    iconTint: Color,
    title: String,
    value: String,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .clip(RoundedCornerShape(12.dp))
            .background(MaterialTheme.colorScheme.surface)
            .padding(vertical = 8.dp, horizontal = 4.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(2.dp)
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Icon(imageVector = icon, contentDescription = null, tint = iconTint, modifier = Modifier.size(12.dp))
            Text(text = title, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.outline)
        }
        Text(
            text = value,
            style = MaterialTheme.typography.titleMedium,
            fontWeight = FontWeight.Black,
            color = MaterialTheme.colorScheme.onSurface
        )
    }
}

@Composable
private fun CalendarDayCell(
    item: CalendarDayItem,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val isEnabled = !item.isFuture

    val backgroundModifier = when {
        item.isGoalReached && item.isCurrentMonth -> {
            Modifier.background(
                brush = Brush.verticalGradient(listOf(FreshSprout, PaddyGreen)),
                shape = RoundedCornerShape(12.dp)
            )
        }
        item.effectiveHydrationMl > 0 && item.isCurrentMonth -> {
            Modifier.background(
                color = AppTheme.waterLight.copy(alpha = 0.6f),
                shape = RoundedCornerShape(12.dp)
            )
        }
        else -> {
            Modifier.background(
                color = MaterialTheme.colorScheme.surface.copy(alpha = if (item.isCurrentMonth) 0.6f else 0.2f),
                shape = RoundedCornerShape(12.dp)
            )
        }
    }

    val borderModifier = when {
        item.isSelected -> Modifier.border(2.dp, AppTheme.waterBlue, RoundedCornerShape(12.dp))
        item.isToday -> Modifier.border(1.5.dp, AppTheme.waterBlue.copy(alpha = 0.6f), RoundedCornerShape(12.dp))
        else -> Modifier
    }

    val textColor = when {
        item.isFuture -> MaterialTheme.colorScheme.outline.copy(alpha = 0.4f)
        !item.isCurrentMonth -> MaterialTheme.colorScheme.outline.copy(alpha = 0.4f)
        item.isGoalReached -> Color.White
        else -> MaterialTheme.colorScheme.onSurface
    }

    Box(
        modifier = modifier
            .height(44.dp)
            .clip(RoundedCornerShape(12.dp))
            .then(backgroundModifier)
            .then(borderModifier)
            .clickable(enabled = isEnabled, onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center
        ) {
            Text(
                text = "${item.dayNumber}",
                fontSize = 13.sp,
                fontWeight = if (item.isToday) FontWeight.Black else (if (item.isCurrentMonth) FontWeight.SemiBold else FontWeight.Normal),
                color = textColor
            )

            if (item.isGoalReached && item.isCurrentMonth) {
                Icon(
                    imageVector = Icons.Default.Check,
                    contentDescription = null,
                    tint = Color.White,
                    modifier = Modifier.size(8.dp)
                )
            } else if (item.effectiveHydrationMl > 0 && item.isCurrentMonth) {
                Box(
                    modifier = Modifier
                        .size(5.dp)
                        .clip(CircleShape)
                        .background(AppTheme.waterBlue)
                )
            } else {
                Spacer(modifier = Modifier.height(5.dp))
            }
        }
    }
}
