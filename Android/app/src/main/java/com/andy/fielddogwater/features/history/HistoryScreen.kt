package com.andy.fielddogwater.features.history

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.ads.AdManager
import com.andy.fielddogwater.ui.theme.AppTheme
import java.time.LocalDate

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HistoryScreen(
    viewModel: HistoryViewModel,
    onNavigateBack: () -> Unit,
    onNavigateToPremium: () -> Unit = {},
    adManager: AdManager? = null,
    modifier: Modifier = Modifier
) {
    val currentMonth by viewModel.currentMonth.collectAsState()
    val calendarMatrix by viewModel.calendarMatrix.collectAsState()
    val monthSummary by viewModel.monthSummary.collectAsState()
    val dayDetail by viewModel.dayDetail.collectAsState()
    val editingRecord by viewModel.editingRecord.collectAsState()

    var showRetroactiveSheet by remember { mutableStateOf(false) }
    var retroTargetDate by remember { mutableStateOf(LocalDate.now().minusDays(1)) }

    Column(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(horizontal = 20.dp, vertical = 16.dp)
    ) {
        // Top Bar
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(bottom = 12.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = stringResource(R.string.history_title),
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.primary
            )

            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(
                    onClick = {
                        retroTargetDate = if (dayDetail.isToday) LocalDate.now().minusDays(1) else dayDetail.date
                        showRetroactiveSheet = true
                    },
                    shape = RoundedCornerShape(12.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = AppTheme.waterBlue)
                ) {
                    Text(text = stringResource(R.string.btn_retroactive_add))
                }

                OutlinedButton(
                    onClick = onNavigateBack,
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Text(text = stringResource(R.string.history_back_home))
                }
            }
        }

        // Scrollable Body: Calendar + Day Details
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(20.dp)
        ) {
            // Calendar History Card
            CalendarHistoryCard(
                currentMonth = currentMonth,
                calendarDays = calendarMatrix,
                monthSummary = monthSummary,
                onPreviousMonth = { viewModel.changeMonth(-1) },
                onNextMonth = { viewModel.changeMonth(1) },
                onSelectDate = { viewModel.selectDate(it) }
            )

            // Day Detail Section
            DayDetailSection(
                summary = dayDetail,
                onPreviousDay = { viewModel.selectPreviousDay() },
                onNextDay = { viewModel.selectNextDay() },
                onAddRecord = { date ->
                    retroTargetDate = if (date == LocalDate.now()) LocalDate.now().minusDays(1) else date
                    showRetroactiveSheet = true
                },
                onEditRecord = { record ->
                    viewModel.startEditing(record)
                }
            )

            Spacer(modifier = Modifier.height(24.dp))
        }
    }

    // Modal Sheets
    if (showRetroactiveSheet) {
        RetroactiveAddSheet(
            viewModel = viewModel,
            onDismiss = { showRetroactiveSheet = false },
            onNavigateToPremium = onNavigateToPremium,
            initialTargetDate = retroTargetDate,
            adManager = adManager
        )
    }

    editingRecord?.let { record ->
        RecordEditSheet(
            record = record,
            viewModel = viewModel,
            onDismiss = { viewModel.stopEditing() },
            onNavigateToPremium = onNavigateToPremium
        )
    }
}
