package com.andy.fielddogwater.features.settings

import android.Manifest
import android.app.TimePickerDialog
import android.content.Intent
import android.net.Uri
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForwardIos
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Alarm
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.Calculate
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.ExpandLess
import androidx.compose.material.icons.filled.ExpandMore
import androidx.compose.material.icons.filled.Flag
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.ListAlt
import androidx.compose.material.icons.filled.LocalCafe
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.OpenInNew
import androidx.compose.material.icons.filled.Pets
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.RecordVoiceOver
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material.icons.filled.Restore
import androidx.compose.material.icons.filled.ShowChart
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.Straighten
import androidx.compose.material.icons.filled.VolumeUp
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material.icons.filled.WaterDrop
import com.andy.fielddogwater.voice.DogVoiceCatalog
import com.andy.fielddogwater.voice.DogVoiceStatus
import com.andy.fielddogwater.voice.VoiceCategory
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.VolumeUnit
import com.andy.fielddogwater.domain.model.WeightUnit
import com.andy.fielddogwater.notifications.HydrationReminderManager
import com.andy.fielddogwater.notifications.ReminderInterval
import com.andy.fielddogwater.ui.components.CountrysideHeaderCard
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.components.PremiumBadge
import com.andy.fielddogwater.ui.i18n.CatalogStrings
import com.andy.fielddogwater.ui.theme.AppTheme
import java.util.Locale
import kotlin.math.roundToInt

@Composable
fun SettingsScreen(
    viewModel: SettingsViewModel,
    onNavigateToPremium: () -> Unit = {},
    onNavigateToHistory: () -> Unit = {},
    onNavigateToStatistics: () -> Unit = {},
    onNavigateToAchievements: () -> Unit = {},
    onNavigateToChallenges: () -> Unit = {},
    onNavigateToDogs: () -> Unit = {},
    onNavigateToCustomDrinks: () -> Unit = {},
    onOpenPrivacyOptions: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    val state by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    var showResetDialog by remember { mutableStateOf(false) }
    var showRecalculateDialog by remember { mutableStateOf(false) }
    var showGoalCalculatorSheet by remember { mutableStateOf(false) }
    var showPrivacyPolicySheet by remember { mutableStateOf(false) }
    var candidateGoal by remember { mutableDoubleStateOf(2000.0) }

    LaunchedEffect(Unit) {
        viewModel.refreshReminders(context)
    }

    val notifPermissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { isGranted ->
        viewModel.setNotificationsEnabled(context, isGranted)
    }

    // Dialogs
    if (showResetDialog) {
        AlertDialog(
            onDismissRequest = { showResetDialog = false },
            title = { Text(text = stringResource(R.string.settings_reset_data_confirm_title)) },
            text = { Text(text = stringResource(R.string.settings_reset_data_confirm_message)) },
            confirmButton = {
                Button(
                    onClick = {
                        viewModel.resetAllData()
                        showResetDialog = false
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
                ) {
                    Text(text = stringResource(R.string.settings_reset_confirm))
                }
            },
            dismissButton = {
                TextButton(onClick = { showResetDialog = false }) {
                    Text(text = stringResource(R.string.common_cancel))
                }
            }
        )
    }

    if (showRecalculateDialog) {
        AlertDialog(
            onDismissRequest = { showRecalculateDialog = false },
            title = { Text(text = stringResource(R.string.settings_recalculate_alert_title)) },
            text = {
                Text(
                    text = stringResource(
                        R.string.settings_recalculate_alert_message,
                        viewModel.formatVolume(candidateGoal)
                    )
                )
            },
            confirmButton = {
                Button(
                    onClick = {
                        viewModel.updateDailyGoal(candidateGoal)
                        showRecalculateDialog = false
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = AppTheme.paddyGreen)
                ) {
                    Text(text = stringResource(R.string.settings_apply_goal), color = Color.White)
                }
            },
            dismissButton = {
                TextButton(onClick = { showRecalculateDialog = false }) {
                    Text(text = stringResource(R.string.common_cancel))
                }
            }
        )
    }

    state.restoreResult?.let { result ->
        AlertDialog(
            onDismissRequest = { viewModel.clearRestoreResult() },
            title = { Text(text = stringResource(R.string.paywall_restore_button)) },
            text = {
                Text(
                    text = when (result) {
                        RestoreResult.Success -> stringResource(R.string.paywall_restore_success)
                        RestoreResult.NoPurchases -> stringResource(R.string.paywall_restore_none)
                        is RestoreResult.Error -> result.message ?: stringResource(R.string.paywall_restore_error)
                    }
                )
            },
            confirmButton = {
                TextButton(onClick = { viewModel.clearRestoreResult() }) {
                    Text(text = stringResource(R.string.common_ok))
                }
            }
        )
    }

    if (showGoalCalculatorSheet) {
        GoalCalculatorSheet(
            initialWeightKg = state.weightKg,
            initialWeightUnit = state.weightUnit,
            initialActivityLevel = state.activityLevel,
            initialDailyGoalMl = state.dailyGoalMl,
            volumeUnit = state.volumeUnit,
            onDismiss = { showGoalCalculatorSheet = false },
            onApply = { weightKg, weightUnit, activityLevel, dailyGoalMl ->
                viewModel.updateWeightAndActivity(
                    weightKg = weightKg,
                    weightUnit = weightUnit,
                    activityLevel = activityLevel,
                    dailyGoalMl = dailyGoalMl
                )
            }
        )
    }

    if (showPrivacyPolicySheet) {
        PrivacyPolicySheet(
            onDismiss = { showPrivacyPolicySheet = false }
        )
    }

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
                text = stringResource(R.string.settings_title),
                style = MaterialTheme.typography.headlineMedium,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.primary
            )
            Text(
                text = stringResource(R.string.settings_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }

        // Section 1: Premium Status Banner
        GlassCard(
            modifier = Modifier
                .fillMaxWidth()
                .clickable { onNavigateToPremium() },
            cornerRadius = 20.dp
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(46.dp)
                            .clip(CircleShape)
                            .background(AppTheme.premiumGradient),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(text = "👑", fontSize = 22.sp)
                    }

                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            Text(
                                text = stringResource(
                                    if (state.isProUnlocked) R.string.settings_pro_unlocked else R.string.settings_pro_upgrade
                                ),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                            if (state.isProUnlocked) {
                                PremiumBadge()
                            }
                        }
                        Text(
                            text = stringResource(
                                if (state.isProUnlocked) R.string.settings_pro_unlocked_desc else R.string.settings_pro_upgrade_desc
                            ),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.ArrowForwardIos,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.outline,
                        modifier = Modifier.size(16.dp)
                    )
                }

                // If user is PRO, show Google Play subscription management option
                if (state.isProUnlocked) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(10.dp))
                            .background(AppTheme.riceGold.copy(alpha = 0.12f))
                            .clickable {
                                val subIntent = Intent(
                                    Intent.ACTION_VIEW,
                                    Uri.parse("https://play.google.com/store/account/subscriptions?package=com.andy.fielddogwater")
                                )
                                context.startActivity(subIntent)
                            }
                            .padding(horizontal = 12.dp, vertical = 8.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Text(
                            text = stringResource(R.string.settings_manage_subscription),
                            style = MaterialTheme.typography.bodySmall,
                            fontWeight = FontWeight.SemiBold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Icon(
                            imageVector = Icons.Default.OpenInNew,
                            contentDescription = null,
                            tint = AppTheme.riceGold,
                            modifier = Modifier.size(14.dp)
                        )
                    }
                }
            }
        }

        // Section: Hydration Reminders & Quiet Hours (Verbatim port of iOS SettingsView Section 2)
        CountrysideHeaderCard(
            title = stringResource(R.string.reminder_section_title),
            subtitle = state.reminders.nextReminderFormatted,
            icon = {
                Icon(
                    imageVector = Icons.Default.Notifications,
                    contentDescription = null,
                    tint = AppTheme.waterBlue,
                    modifier = Modifier.size(20.dp)
                )
            }
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                // Toggle with Dog Alarm Icon & Next Reminder
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Image(
                        painter = painterResource(id = R.drawable.dog_reminder_alarm),
                        contentDescription = null,
                        modifier = Modifier
                            .size(52.dp)
                            .shadow(
                                elevation = 4.dp,
                                shape = RoundedCornerShape(14.dp),
                                ambientColor = Color.Black.copy(alpha = 0.08f),
                                spotColor = Color.Black.copy(alpha = 0.08f)
                            )
                            .clip(RoundedCornerShape(14.dp))
                    )

                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.reminder_enable_label),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.SemiBold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = state.reminders.nextReminderFormatted,
                            style = MaterialTheme.typography.labelSmall,
                            color = AppTheme.paddyGreen,
                            fontWeight = FontWeight.Medium
                        )
                    }

                    Switch(
                        checked = state.reminders.notificationsEnabled,
                        onCheckedChange = { isChecked ->
                            if (isChecked) {
                                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                                    !HydrationReminderManager.hasNotificationPermission(context)
                                ) {
                                    notifPermissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
                                } else {
                                    viewModel.setNotificationsEnabled(context, true)
                                }
                            } else {
                                viewModel.setNotificationsEnabled(context, false)
                            }
                        }
                    )
                }

                if (state.reminders.notificationsEnabled) {
                    HorizontalDivider()

                    // Start Time Row
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                TimePickerDialog(
                                    context,
                                    { _, hour, minute ->
                                        viewModel.setStartTime(context, hour, minute)
                                    },
                                    state.reminders.startHour,
                                    state.reminders.startMinute,
                                    true
                                ).show()
                            }
                            .padding(vertical = 4.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.reminder_start_label),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = String.format(Locale.getDefault(), "%02d:%02d", state.reminders.startHour, state.reminders.startMinute),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.waterBlue
                        )
                    }

                    // End Time Row
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                TimePickerDialog(
                                    context,
                                    { _, hour, minute ->
                                        viewModel.setEndTime(context, hour, minute)
                                    },
                                    state.reminders.endHour,
                                    state.reminders.endMinute,
                                    true
                                ).show()
                            }
                            .padding(vertical = 4.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.reminder_end_label),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = String.format(Locale.getDefault(), "%02d:%02d", state.reminders.endHour, state.reminders.endMinute),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.waterBlue
                        )
                    }

                    // Reminder Interval
                    Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Text(
                            text = stringResource(R.string.reminder_interval_label),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(RoundedCornerShape(10.dp))
                                .background(MaterialTheme.colorScheme.surfaceVariant)
                                .padding(2.dp),
                            horizontalArrangement = Arrangement.spacedBy(2.dp)
                        ) {
                            ReminderInterval.entries.forEach { interval ->
                                val isSelected = state.reminders.intervalMinutes == interval.minutes
                                Box(
                                    modifier = Modifier
                                        .weight(1f)
                                        .clip(RoundedCornerShape(8.dp))
                                        .background(if (isSelected) AppTheme.waterBlue else Color.Transparent)
                                        .clickable { viewModel.setIntervalMinutes(context, interval.minutes) }
                                        .padding(vertical = 6.dp),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Text(
                                        text = when (interval) {
                                            ReminderInterval.THIRTY_MINUTES -> "30m"
                                            ReminderInterval.ONE_HOUR -> "1h"
                                            ReminderInterval.TWO_HOURS -> "2h"
                                            ReminderInterval.THREE_HOURS -> "3h"
                                            ReminderInterval.FOUR_HOURS -> "4h"
                                        },
                                        style = MaterialTheme.typography.labelSmall,
                                        fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                                        color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                                    )
                                }
                            }
                        }
                    }

                    // Quiet Hours Toggle
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.reminder_quiet_hours_label),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Switch(
                            checked = state.reminders.quietHoursEnabled,
                            onCheckedChange = { viewModel.setQuietHoursEnabled(context, it) }
                        )
                    }

                    if (state.reminders.quietHoursEnabled) {
                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    TimePickerDialog(
                                        context,
                                        { _, hour, minute ->
                                            viewModel.setQuietStartTime(context, hour, minute)
                                        },
                                        state.reminders.quietStartHour,
                                        state.reminders.quietStartMinute,
                                        true
                                    ).show()
                                }
                                .padding(vertical = 4.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = stringResource(R.string.reminder_quiet_start_label),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = String.format(Locale.getDefault(), "%02d:%02d", state.reminders.quietStartHour, state.reminders.quietStartMinute),
                                style = MaterialTheme.typography.bodySmall,
                                fontWeight = FontWeight.SemiBold,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                        }

                        Row(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    TimePickerDialog(
                                        context,
                                        { _, hour, minute ->
                                            viewModel.setQuietEndTime(context, hour, minute)
                                        },
                                        state.reminders.quietEndHour,
                                        state.reminders.quietEndMinute,
                                        true
                                    ).show()
                                }
                                .padding(vertical = 4.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = stringResource(R.string.reminder_quiet_end_label),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = String.format(Locale.getDefault(), "%02d:%02d", state.reminders.quietEndHour, state.reminders.quietEndMinute),
                                style = MaterialTheme.typography.bodySmall,
                                fontWeight = FontWeight.SemiBold,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                        }
                    }

                    // Recommended intake per reminder
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.reminder_recommended_amount_label),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = viewModel.formatVolume(state.reminders.recommendedIntakeMl),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.waterBlue
                        )
                    }
                }
            }
        }

        // Section: Companion Dog Voice Interaction (Voice Interaction Phase 1)
        CountrysideHeaderCard(
            title = stringResource(R.string.settings_section_voice_title),
            subtitle = stringResource(R.string.settings_section_voice_subtitle),
            icon = {
                Icon(
                    imageVector = Icons.Default.RecordVoiceOver,
                    contentDescription = null,
                    tint = AppTheme.paddyGreen,
                    modifier = Modifier.size(20.dp)
                )
            }
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                // 1. Voice Master Switch
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.settings_voice_switch_title),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.SemiBold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = stringResource(R.string.settings_voice_switch_desc),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                    Switch(
                        checked = state.voiceSettings.isEnabled,
                        onCheckedChange = { isChecked ->
                            viewModel.setVoiceEnabled(isChecked)
                        }
                    )
                }

                if (state.voiceSettings.isEnabled) {
                    HorizontalDivider()

                    // 2. Volume Slider (0% ~ 100%)
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = stringResource(R.string.settings_voice_volume_title),
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Medium,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                            Text(
                                text = "${(state.voiceSettings.volume * 100).toInt()}%",
                                style = MaterialTheme.typography.labelMedium,
                                fontWeight = FontWeight.Bold,
                                color = AppTheme.paddyGreen
                            )
                        }
                        Slider(
                            value = state.voiceSettings.volume,
                            onValueChange = { viewModel.setVoiceVolume(it) },
                            valueRange = 0.0f..1.0f,
                            colors = SliderDefaults.colors(
                                thumbColor = AppTheme.paddyGreen,
                                activeTrackColor = AppTheme.paddyGreen
                            )
                        )
                    }

                    HorizontalDivider()

                    // 3. Speech Rate Slider (0.8x ~ 1.2x)
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = stringResource(R.string.settings_voice_speed_title),
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Medium,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                            Text(
                                text = String.format(Locale.getDefault(), "%.1fx", state.voiceSettings.speechRate),
                                style = MaterialTheme.typography.labelMedium,
                                fontWeight = FontWeight.Bold,
                                color = AppTheme.paddyGreen
                            )
                        }
                        Slider(
                            value = state.voiceSettings.speechRate,
                            onValueChange = { viewModel.setVoiceSpeechRate(it) },
                            valueRange = 0.8f..1.2f,
                            steps = 3,
                            colors = SliderDefaults.colors(
                                thumbColor = AppTheme.paddyGreen,
                                activeTrackColor = AppTheme.paddyGreen
                            )
                        )
                    }

                    HorizontalDivider()

                    // 4. Engine & Language Status Badge
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(12.dp))
                            .background(MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f))
                            .padding(horizontal = 12.dp, vertical = 8.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        val statusText = when (state.voiceEngineInfo.status) {
                            DogVoiceStatus.READY -> stringResource(R.string.settings_voice_engine_ready)
                            DogVoiceStatus.LANGUAGE_MISSING_DATA -> stringResource(R.string.settings_voice_engine_missing_data)
                            DogVoiceStatus.LANGUAGE_NOT_SUPPORTED -> stringResource(R.string.settings_voice_engine_not_supported)
                            DogVoiceStatus.INITIALIZING -> stringResource(R.string.settings_voice_engine_initializing)
                            else -> stringResource(R.string.settings_voice_engine_error)
                        }
                        val statusIcon = when (state.voiceEngineInfo.status) {
                            DogVoiceStatus.READY -> Icons.Default.CheckCircle
                            DogVoiceStatus.LANGUAGE_MISSING_DATA -> Icons.Default.Warning
                            DogVoiceStatus.LANGUAGE_NOT_SUPPORTED -> Icons.Default.Info
                            else -> Icons.Default.Info
                        }
                        val statusColor = when (state.voiceEngineInfo.status) {
                            DogVoiceStatus.READY -> AppTheme.paddyGreen
                            DogVoiceStatus.LANGUAGE_MISSING_DATA -> Color(0xFFFF9800)
                            else -> MaterialTheme.colorScheme.error
                        }

                        Icon(
                            imageVector = statusIcon,
                            contentDescription = null,
                            tint = statusColor,
                            modifier = Modifier.size(18.dp)
                        )
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = stringResource(R.string.settings_voice_engine_title),
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                            Text(
                                text = if (state.voiceEngineInfo.currentLanguage.isNotBlank()) {
                                    "${state.voiceEngineInfo.engineName.ifBlank { "Android TTS" }} · $statusText (${state.voiceEngineInfo.currentLanguage})"
                                } else {
                                    "${state.voiceEngineInfo.engineName.ifBlank { "Android TTS" }} · $statusText"
                                },
                                style = MaterialTheme.typography.bodySmall,
                                fontWeight = FontWeight.Medium,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                        }
                    }

                    // 5. Test Voice Button (Plays Xiaoyi M4A via unified DogVoiceManager)
                    Button(
                        onClick = { viewModel.testVoice() },
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(44.dp),
                        shape = RoundedCornerShape(12.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = if (state.isVoiceSpeaking) AppTheme.freshSprout else AppTheme.paddyGreen
                        )
                    ) {
                        if (state.isVoiceSpeaking) {
                            Icon(
                                imageVector = Icons.Default.VolumeUp,
                                contentDescription = null,
                                modifier = Modifier.size(18.dp)
                            )
                            Spacer(Modifier.width(8.dp))
                            Text(
                                text = stringResource(R.string.settings_voice_test_speaking),
                                fontWeight = FontWeight.Bold
                            )
                        } else {
                            Icon(
                                imageVector = Icons.Default.PlayArrow,
                                contentDescription = null,
                                modifier = Modifier.size(18.dp)
                            )
                            Spacer(Modifier.width(8.dp))
                            Text(
                                text = stringResource(R.string.settings_voice_test_button),
                                fontWeight = FontWeight.Bold
                            )
                        }
                    }

                    HorizontalDivider()

                    // 6. Voice Categories Audition Section (All 6 Categories, 40 Lines)
                    var selectedCategory by remember { mutableStateOf(VoiceCategory.GREETING) }
                    var isAuditionExpanded by remember { mutableStateOf(true) }
                    val isEnglish = Locale.getDefault().language == "en"

                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(8.dp))
                            .clickable { isAuditionExpanded = !isAuditionExpanded }
                            .padding(vertical = 4.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column {
                            Text(
                                text = if (isEnglish) "Voice Line Audition (40 Lines)" else "語音分類抽測（Xiaoyi 40 句資產）",
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                            Text(
                                text = if (isEnglish) "Select category and line to audition" else "點選分類與個別台詞進行試聽驗收",
                                style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                        IconButton(onClick = { isAuditionExpanded = !isAuditionExpanded }) {
                            Icon(
                                imageVector = if (isAuditionExpanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore,
                                contentDescription = null,
                                tint = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }

                    if (isAuditionExpanded) {
                        // Category Selector (Scrollable Row of FilterChips)
                        LazyRow(
                            horizontalArrangement = Arrangement.spacedBy(8.dp),
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            val categories = if (isEnglish) {
                                listOf(
                                    VoiceCategory.GREETING to "Greeting (5)",
                                    VoiceCategory.PETTING to "Petting (10)",
                                    VoiceCategory.DRINKING to "Drinking (8)",
                                    VoiceCategory.REMINDER to "Reminder (6)",
                                    VoiceCategory.CELEBRATION to "Celebration (5)",
                                    VoiceCategory.SLEEP_WAKEUP to "Sleep & Wakeup (6)"
                                )
                            } else {
                                listOf(
                                    VoiceCategory.GREETING to "打招呼 (5)",
                                    VoiceCategory.PETTING to "摸摸撒嬌 (10)",
                                    VoiceCategory.DRINKING to "喝水 (8)",
                                    VoiceCategory.REMINDER to "提醒 (6)",
                                    VoiceCategory.CELEBRATION to "慶祝 (5)",
                                    VoiceCategory.SLEEP_WAKEUP to "作息 (6)"
                                )
                            }
                            items(categories) { (category, title) ->
                                val isSelected = selectedCategory == category
                                FilterChip(
                                    selected = isSelected,
                                    onClick = { selectedCategory = category },
                                    label = {
                                        Text(
                                            text = title,
                                            style = MaterialTheme.typography.labelMedium,
                                            fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal
                                        )
                                    },
                                    colors = FilterChipDefaults.filterChipColors(
                                        selectedContainerColor = AppTheme.freshSprout.copy(alpha = 0.35f),
                                        selectedLabelColor = AppTheme.paddyGreen
                                    )
                                )
                            }
                        }

                        // Lines for selected category
                        val categoryLines = remember(selectedCategory) {
                            DogVoiceCatalog.linesForCategory(selectedCategory)
                        }

                        Column(
                            verticalArrangement = Arrangement.spacedBy(6.dp),
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            categoryLines.forEach { line ->
                                val isHighlighted = line.id in listOf("by_greeting_02", "by_petting_05", "by_drinking_03")
                                Surface(
                                    modifier = Modifier.fillMaxWidth(),
                                    shape = RoundedCornerShape(8.dp),
                                    color = if (isHighlighted) AppTheme.freshSprout.copy(alpha = 0.12f) else MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.3f),
                                    border = if (isHighlighted) BorderStroke(1.dp, AppTheme.paddyGreen.copy(alpha = 0.5f)) else null
                                ) {
                                    Row(
                                        modifier = Modifier
                                            .fillMaxWidth()
                                            .padding(horizontal = 10.dp, vertical = 6.dp),
                                        verticalAlignment = Alignment.CenterVertically,
                                        horizontalArrangement = Arrangement.SpaceBetween
                                    ) {
                                        Column(modifier = Modifier.weight(1f)) {
                                            Row(
                                                verticalAlignment = Alignment.CenterVertically,
                                                horizontalArrangement = Arrangement.spacedBy(6.dp)
                                            ) {
                                                Text(
                                                    text = line.id,
                                                    style = MaterialTheme.typography.labelSmall,
                                                    fontWeight = FontWeight.Bold,
                                                    color = if (isHighlighted) AppTheme.paddyGreen else MaterialTheme.colorScheme.onSurfaceVariant
                                                )
                                                if (isHighlighted) {
                                                    Surface(
                                                        shape = RoundedCornerShape(4.dp),
                                                        color = AppTheme.paddyGreen
                                                    ) {
                                                        Text(
                                                            text = if (isEnglish) "Key Test" else "重點抽測",
                                                            modifier = Modifier.padding(horizontal = 4.dp, vertical = 1.dp),
                                                            style = MaterialTheme.typography.labelSmall.copy(fontSize = 9.sp),
                                                            color = Color.White,
                                                            fontWeight = FontWeight.Bold
                                                        )
                                                    }
                                                }
                                            }
                                            Text(
                                                text = line.localizedSubtitle(isEnglish),
                                                style = MaterialTheme.typography.bodySmall,
                                                color = MaterialTheme.colorScheme.onSurface
                                            )
                                        }

                                        IconButton(
                                            onClick = { viewModel.testVoiceLine(line.id) },
                                            modifier = Modifier.size(32.dp)
                                        ) {
                                            Icon(
                                                imageVector = Icons.Default.PlayArrow,
                                                contentDescription = "Play ${line.id}",
                                                tint = AppTheme.paddyGreen,
                                                modifier = Modifier.size(20.dp)
                                            )
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Section 2: Personal Profile & Units
        CountrysideHeaderCard(
            title = stringResource(R.string.settings_section_goal_title),
            subtitle = stringResource(R.string.settings_section_goal_subtitle),
            icon = {
                Icon(
                    imageVector = Icons.Default.WaterDrop,
                    contentDescription = null,
                    tint = AppTheme.waterBlue,
                    modifier = Modifier.size(20.dp)
                )
            }
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                // Volume Unit Picker
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = stringResource(R.string.settings_volume_unit),
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Medium,
                        color = MaterialTheme.colorScheme.onSurface
                    )

                    Row(
                        modifier = Modifier
                            .clip(RoundedCornerShape(8.dp))
                            .background(MaterialTheme.colorScheme.surfaceVariant)
                            .padding(2.dp),
                        horizontalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        VolumeUnit.entries.forEach { unit ->
                            val isSelected = state.volumeUnit == unit
                            Box(
                                modifier = Modifier
                                    .clip(RoundedCornerShape(6.dp))
                                    .background(if (isSelected) AppTheme.paddyGreen else Color.Transparent)
                                    .clickable { viewModel.updateVolumeUnit(unit) }
                                    .padding(horizontal = 10.dp, vertical = 4.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = unit.symbol,
                                    style = MaterialTheme.typography.labelSmall,
                                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                                    color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                                )
                            }
                        }
                    }
                }

                // Daily Goal Display + Stepper
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = stringResource(R.string.settings_daily_goal_label),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = viewModel.formatVolume(state.dailyGoalMl),
                            style = MaterialTheme.typography.headlineMedium,
                            fontWeight = FontWeight.Black,
                            color = AppTheme.waterBlue
                        )
                    }

                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        IconButton(
                            onClick = { viewModel.adjustGoalBy(-50.0) },
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(MaterialTheme.colorScheme.surfaceVariant)
                        ) {
                            Icon(Icons.Default.Remove, contentDescription = stringResource(R.string.settings_decrease_50ml))
                        }

                        IconButton(
                            onClick = { viewModel.adjustGoalBy(50.0) },
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(MaterialTheme.colorScheme.surfaceVariant)
                        ) {
                            Icon(Icons.Default.Add, contentDescription = stringResource(R.string.settings_increase_50ml))
                        }
                    }
                }

                // Goal Slider
                Slider(
                    value = state.dailyGoalMl.toFloat(),
                    onValueChange = { viewModel.updateDailyGoal(it.toDouble()) },
                    valueRange = 1000f..4500f,
                    steps = 69,
                    colors = SliderDefaults.colors(
                        thumbColor = AppTheme.paddyGreen,
                        activeTrackColor = AppTheme.paddyGreen
                    )
                )

                // Weight Display + Weight Unit Picker
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = stringResource(R.string.settings_weight_label),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = viewModel.formatWeight(state.weightKg),
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                    }

                    Row(
                        modifier = Modifier
                            .clip(RoundedCornerShape(8.dp))
                            .background(MaterialTheme.colorScheme.surfaceVariant)
                            .padding(2.dp),
                        horizontalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        WeightUnit.entries.forEach { unit ->
                            val isSelected = state.weightUnit == unit
                            Box(
                                modifier = Modifier
                                    .clip(RoundedCornerShape(6.dp))
                                    .background(if (isSelected) AppTheme.paddyGreen else Color.Transparent)
                                    .clickable { viewModel.updateWeightUnit(unit) }
                                    .padding(horizontal = 10.dp, vertical = 4.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = unit.symbol,
                                    style = MaterialTheme.typography.labelSmall,
                                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                                    color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                                )
                            }
                        }
                    }
                }

                // Activity Level selector chips
                Text(
                    text = stringResource(R.string.settings_activity_intensity_label),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    ActivityLevel.entries.forEach { level ->
                        val isSelected = state.activityLevel == level
                        Box(
                            modifier = Modifier
                                .weight(1f)
                                .clip(RoundedCornerShape(12.dp))
                                .background(
                                    if (isSelected) AppTheme.paddyGreen.copy(alpha = 0.15f)
                                    else MaterialTheme.colorScheme.surfaceVariant
                                )
                                .clickable { viewModel.updateActivityLevel(level) }
                                .padding(vertical = 8.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = stringResource(CatalogStrings.activityTitleRes(level)),
                                style = MaterialTheme.typography.labelSmall,
                                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                                color = if (isSelected) AppTheme.paddyGreen else MaterialTheme.colorScheme.onSurface
                            )
                        }
                    }
                }

                // Recalculate button
                OutlinedButton(
                    onClick = {
                        candidateGoal = viewModel.recalculateRecommendedGoal()
                        showRecalculateDialog = true
                    },
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.AutoAwesome,
                        contentDescription = null,
                        tint = AppTheme.paddyGreen,
                        modifier = Modifier.size(16.dp)
                    )
                    Spacer(modifier = Modifier.size(6.dp))
                    Text(text = stringResource(R.string.settings_recalculate_goal))
                }

                // Goal Calculator sheet button
                Button(
                    onClick = { showGoalCalculatorSheet = true },
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(containerColor = AppTheme.paddyGreen.copy(alpha = 0.12f)),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Calculate,
                        contentDescription = null,
                        tint = AppTheme.paddyGreen,
                        modifier = Modifier.size(18.dp)
                    )
                    Spacer(modifier = Modifier.size(8.dp))
                    Text(
                        text = stringResource(R.string.settings_calculator_button),
                        fontWeight = FontWeight.SemiBold,
                        color = AppTheme.paddyGreen
                    )
                    Spacer(modifier = Modifier.weight(1f))
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.ArrowForwardIos,
                        contentDescription = null,
                        tint = AppTheme.paddyGreen,
                        modifier = Modifier.size(12.dp)
                    )
                }
            }
        }

        // Section 3: Data Hub
        CountrysideHeaderCard(
            title = stringResource(R.string.settings_section_hub_title),
            subtitle = stringResource(R.string.settings_section_hub_subtitle),
            icon = {
                Icon(
                    imageVector = Icons.Default.ListAlt,
                    contentDescription = null,
                    tint = AppTheme.waterBlue,
                    modifier = Modifier.size(20.dp)
                )
            }
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                SettingsActionRow(
                    icon = Icons.Default.ListAlt,
                    title = stringResource(R.string.settings_history_link),
                    onClick = onNavigateToHistory
                )
                SettingsActionRow(
                    icon = Icons.Default.ShowChart,
                    title = stringResource(R.string.settings_stats_link),
                    onClick = onNavigateToStatistics
                )
                SettingsActionRow(
                    icon = Icons.Default.Flag,
                    title = stringResource(R.string.settings_challenges_link),
                    onClick = onNavigateToChallenges
                )
                SettingsActionRow(
                    icon = Icons.Default.Star,
                    title = stringResource(R.string.settings_achievements_link),
                    onClick = onNavigateToAchievements
                )
                SettingsActionRow(
                    icon = Icons.Default.Pets,
                    title = stringResource(R.string.settings_dog_catalog),
                    onClick = onNavigateToDogs
                )
                SettingsActionRow(
                    icon = Icons.Default.LocalCafe,
                    title = stringResource(R.string.settings_custom_drinks_link),
                    onClick = onNavigateToCustomDrinks
                )
            }
        }

        // Section 4: Data Management
        CountrysideHeaderCard(
            title = stringResource(R.string.settings_section_data_title),
            subtitle = stringResource(R.string.settings_section_data_subtitle),
            icon = {
                Icon(
                    imageVector = Icons.Default.DeleteOutline,
                    contentDescription = null,
                    tint = Color.Red,
                    modifier = Modifier.size(20.dp)
                )
            }
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { showResetDialog = true }
                        .padding(vertical = 6.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.DeleteOutline,
                            contentDescription = null,
                            tint = Color.Red,
                            modifier = Modifier.size(20.dp)
                        )
                        Text(
                            text = stringResource(R.string.settings_reset_data_button),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.SemiBold,
                            color = Color.Red
                        )
                    }
                    Icon(
                        imageVector = Icons.AutoMirrored.Filled.ArrowForwardIos,
                        contentDescription = null,
                        tint = MaterialTheme.colorScheme.outline,
                        modifier = Modifier.size(14.dp)
                    )
                }

                Text(
                    text = stringResource(R.string.settings_reset_data_footer),
                    style = MaterialTheme.typography.bodySmall,
                    fontSize = 11.sp,
                    color = MaterialTheme.colorScheme.outline,
                    lineHeight = 16.sp
                )
            }
        }

        // Section 5: About & Legal
        CountrysideHeaderCard(
            title = stringResource(R.string.settings_section_about_title),
            subtitle = stringResource(R.string.settings_section_about_subtitle),
            icon = {
                Icon(
                    imageVector = Icons.Default.Info,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.primary,
                    modifier = Modifier.size(20.dp)
                )
            }
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                val context = LocalContext.current
                val appVersionDisplay = remember(context) {
                    runCatching {
                        val pInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            context.packageManager.getPackageInfo(context.packageName, android.content.pm.PackageManager.PackageInfoFlags.of(0))
                        } else {
                            @Suppress("DEPRECATION")
                            context.packageManager.getPackageInfo(context.packageName, 0)
                        }
                        val buildNumber = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                            pInfo.longVersionCode
                        } else {
                            @Suppress("DEPRECATION")
                            pInfo.versionCode.toLong()
                        }
                        "${pInfo.versionName} (Build $buildNumber)"
                    }.getOrDefault("1.0.5 (Build 8)")
                }
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = stringResource(R.string.settings_app_version_label),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    Text(
                        text = appVersionDisplay,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.outline
                    )
                }

                // Restore Purchases
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { if (!state.isRestoring) viewModel.restorePurchases() }
                        .padding(vertical = 8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Restore,
                            contentDescription = null,
                            tint = AppTheme.riceGold,
                            modifier = Modifier.size(20.dp)
                        )
                        Text(
                            text = stringResource(R.string.paywall_restore_button),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.Medium,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                    }
                    if (state.isRestoring) {
                        CircularProgressIndicator(
                            modifier = Modifier.size(16.dp),
                            strokeWidth = 2.dp,
                            color = AppTheme.riceGold
                        )
                    } else {
                        Icon(
                            imageVector = Icons.AutoMirrored.Filled.ArrowForwardIos,
                            contentDescription = null,
                            tint = MaterialTheme.colorScheme.outline,
                            modifier = Modifier.size(14.dp)
                        )
                    }
                }

                // Privacy Policy
                SettingsActionRow(
                    icon = Icons.Default.Lock,
                    title = stringResource(R.string.settings_privacy_policy),
                    onClick = { showPrivacyPolicySheet = true }
                )

                // UMP Privacy Options (GDPR / EEA Requirement)
                if (state.isPrivacyOptionsRequired) {
                    SettingsActionRow(
                        icon = Icons.Default.Lock,
                        title = stringResource(R.string.settings_privacy_options),
                        onClick = onOpenPrivacyOptions
                    )
                }

                // Terms of Service
                SettingsActionRow(
                    icon = Icons.Default.OpenInNew,
                    title = stringResource(R.string.settings_terms_of_service),
                    onClick = {
                        val browserIntent = Intent(
                            Intent.ACTION_VIEW,
                            Uri.parse("https://chunchiech.github.io/FieldDogWater-Support/terms.html")
                        )
                        context.startActivity(browserIntent)
                    }
                )
            }
        }

        Spacer(modifier = Modifier.height(20.dp))
    }
}

@Composable
private fun SettingsActionRow(
    icon: ImageVector,
    title: String,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() }
            .padding(vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.primary,
                modifier = Modifier.size(20.dp)
            )
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium,
                color = MaterialTheme.colorScheme.onSurface
            )
        }
        Icon(
            imageVector = Icons.AutoMirrored.Filled.ArrowForwardIos,
            contentDescription = null,
            tint = MaterialTheme.colorScheme.outline,
            modifier = Modifier.size(14.dp)
        )
    }
}
