package com.andy.fielddogwater.features.settings

import android.content.Intent
import android.net.Uri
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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForwardIos
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.Info
import androidx.compose.material.icons.filled.ListAlt
import androidx.compose.material.icons.filled.OpenInNew
import androidx.compose.material.icons.filled.Pets
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material.icons.filled.Restore
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.ui.components.CountrysideHeaderCard
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.components.PremiumBadge
import com.andy.fielddogwater.ui.theme.AppTheme
import kotlin.math.roundToInt
import com.andy.fielddogwater.ui.i18n.CatalogStrings

@Composable
fun SettingsScreen(
    viewModel: SettingsViewModel,
    onNavigateToPremium: () -> Unit = {},
    onNavigateToHistory: () -> Unit = {},
    onNavigateToDogs: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    val state by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    var showResetDialog by remember { mutableStateOf(false) }
    var showRecalculateDialog by remember { mutableStateOf(false) }
    var candidateGoal by remember { mutableDoubleStateOf(2000.0) }

    // Dialogs
    if (showResetDialog) {
        AlertDialog(
            onDismissRequest = { showResetDialog = false },
            title = { Text(text = stringResource(R.string.settings_reset_dialog_title)) },
            text = { Text(text = stringResource(R.string.settings_reset_dialog_message)) },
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
            title = { Text(text = stringResource(R.string.settings_apply_suggested_title)) },
            text = {
                Text(
                    text = stringResource(
                        R.string.settings_apply_suggested_message,
                        state.weightKg.roundToInt(),
                        stringResource(CatalogStrings.activityTitleRes(state.activityLevel)),
                        candidateGoal.roundToInt()
                    )
                )
            },
            confirmButton = {
                Button(
                    onClick = {
                        viewModel.updateDailyGoal(candidateGoal)
                        showRecalculateDialog = false
                    }
                ) {
                    Text(text = stringResource(R.string.settings_apply_goal))
                }
            },
            dismissButton = {
                TextButton(onClick = { showRecalculateDialog = false }) {
                    Text(text = stringResource(R.string.common_cancel))
                }
            }
        )
    }

    state.restoreMessageRes?.let { msgRes ->
        AlertDialog(
            onDismissRequest = { viewModel.clearRestoreMessage() },
            title = { Text(text = stringResource(R.string.settings_restore_dialog_title)) },
            text = { Text(text = stringResource(msgRes)) },
            confirmButton = {
                TextButton(onClick = { viewModel.clearRestoreMessage() }) {
                    Text(text = stringResource(R.string.common_ok))
                }
            }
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
        }

        // Section 2: Daily Hydration Goal Adjustment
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
                // Goal Display + Stepper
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
                            text = "${state.dailyGoalMl.roundToInt()} ml",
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

                // Slider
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
            }
        }

        // Section 3: Data & Hub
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
                    title = stringResource(R.string.settings_hydration_history),
                    onClick = onNavigateToHistory
                )
                SettingsActionRow(
                    icon = Icons.Default.Pets,
                    title = stringResource(R.string.settings_dog_catalog),
                    onClick = onNavigateToDogs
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
                        text = stringResource(R.string.settings_reset_data_row),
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
                        text = "1.0.3 (Build 4)",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.outline
                    )
                }

                SettingsActionRow(
                    icon = Icons.Default.Restore,
                    title = stringResource(R.string.settings_restore_purchases),
                    onClick = { viewModel.restorePurchases() }
                )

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

                SettingsActionRow(
                    icon = Icons.Default.OpenInNew,
                    title = stringResource(R.string.settings_privacy_policy),
                    onClick = {
                        val browserIntent = Intent(
                            Intent.ACTION_VIEW,
                            Uri.parse("https://chunchiech.github.io/FieldDogWater-Support/privacy.html")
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
