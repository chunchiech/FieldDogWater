package com.andy.fielddogwater.features.settings

import androidx.compose.foundation.background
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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Info
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.domain.calculator.HydrationCalculator
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.VolumeUnit
import com.andy.fielddogwater.domain.model.WeightUnit
import com.andy.fielddogwater.ui.components.CountrysideHeaderCard
import com.andy.fielddogwater.ui.i18n.CatalogStrings
import com.andy.fielddogwater.ui.theme.AppTheme
import kotlin.math.roundToInt

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun GoalCalculatorSheet(
    initialWeightKg: Double,
    initialWeightUnit: WeightUnit,
    initialActivityLevel: ActivityLevel,
    initialDailyGoalMl: Double,
    volumeUnit: VolumeUnit,
    onDismiss: () -> Unit,
    onApply: (weightKg: Double, weightUnit: WeightUnit, activityLevel: ActivityLevel, dailyGoalMl: Double) -> Unit
) {
    var selectedUnit by remember { mutableStateOf(initialWeightUnit) }
    var weightValue by remember {
        mutableFloatStateOf(initialWeightUnit.fromKg(initialWeightKg).toFloat())
    }
    var selectedActivity by remember { mutableStateOf(initialActivityLevel) }
    var useManualOverride by remember { mutableStateOf(false) }
    var customGoalMl by remember { mutableDoubleStateOf(initialDailyGoalMl) }

    val weightInKg = selectedUnit.toKg(weightValue.toDouble())
    val recommendedGoalMl = HydrationCalculator.estimateDailyGoal(weightInKg, selectedActivity)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        containerColor = MaterialTheme.colorScheme.surface
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Header with navigation actions
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                TextButton(onClick = onDismiss) {
                    Text(text = stringResource(R.string.common_cancel))
                }

                Text(
                    text = stringResource(R.string.calculator_nav_title),
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface
                )

                Button(
                    onClick = {
                        val finalGoal = if (useManualOverride) customGoalMl else recommendedGoalMl
                        onApply(weightInKg, selectedUnit, selectedActivity, finalGoal)
                        onDismiss()
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = AppTheme.paddyGreen),
                    shape = RoundedCornerShape(12.dp)
                ) {
                    Text(
                        text = stringResource(R.string.calculator_apply_button),
                        fontWeight = FontWeight.Bold,
                        color = Color.White
                    )
                }
            }

            // Section 1: Inputs
            CountrysideHeaderCard(
                title = stringResource(R.string.calculator_weight_label),
                subtitle = stringResource(R.string.settings_section_goal_subtitle),
                icon = {
                    Icon(
                        imageVector = Icons.Default.Info,
                        contentDescription = null,
                        tint = AppTheme.waterBlue,
                        modifier = Modifier.size(20.dp)
                    )
                }
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    // Segmented Unit Selector
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(12.dp))
                            .background(MaterialTheme.colorScheme.surfaceVariant)
                            .padding(4.dp),
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        WeightUnit.entries.forEach { unit ->
                            val isSelected = selectedUnit == unit
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .clip(RoundedCornerShape(8.dp))
                                    .background(if (isSelected) AppTheme.paddyGreen else Color.Transparent)
                                    .clickable {
                                        if (selectedUnit != unit) {
                                            if (selectedUnit == WeightUnit.KG && unit == WeightUnit.LBS) {
                                                weightValue = (weightValue * WeightUnit.KG_TO_LBS_FACTOR).toFloat()
                                            } else if (selectedUnit == WeightUnit.LBS && unit == WeightUnit.KG) {
                                                weightValue = (weightValue * WeightUnit.LBS_TO_KG_FACTOR).toFloat()
                                            }
                                            selectedUnit = unit
                                        }
                                    }
                                    .padding(vertical = 8.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = stringResource(unit.displayNameRes),
                                    style = MaterialTheme.typography.labelMedium,
                                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                                    color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface
                                )
                            }
                        }
                    }

                    // Weight Display
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.calculator_weight_label),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = "${weightValue.roundToInt()} ${selectedUnit.symbol}",
                            style = MaterialTheme.typography.titleLarge,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.waterBlue
                        )
                    }

                    // Weight Slider
                    val minWeight = if (selectedUnit == WeightUnit.KG) 30f else 66f
                    val maxWeight = if (selectedUnit == WeightUnit.KG) 180f else 400f
                    Slider(
                        value = weightValue.coerceIn(minWeight, maxWeight),
                        onValueChange = { weightValue = it },
                        valueRange = minWeight..maxWeight,
                        colors = SliderDefaults.colors(
                            thumbColor = AppTheme.waterBlue,
                            activeTrackColor = AppTheme.waterBlue
                        )
                    )

                    // Activity Level Selector
                    Text(
                        text = stringResource(R.string.calculator_activity_label),
                        style = MaterialTheme.typography.bodyMedium,
                        fontWeight = FontWeight.Medium,
                        color = MaterialTheme.colorScheme.onSurface
                    )

                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        ActivityLevel.entries.forEach { level ->
                            val isSelected = selectedActivity == level
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .clip(RoundedCornerShape(12.dp))
                                    .background(
                                        if (isSelected) AppTheme.paddyGreen.copy(alpha = 0.15f)
                                        else MaterialTheme.colorScheme.surfaceVariant
                                    )
                                    .clickable { selectedActivity = level }
                                    .padding(vertical = 10.dp),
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
                }
            }

            // Section 2: Recommended Output & Manual Override
            CountrysideHeaderCard(
                title = stringResource(R.string.calculator_estimated_result),
                subtitle = stringResource(R.string.calculator_recommended_goal),
                icon = {
                    Icon(
                        imageVector = Icons.Default.Info,
                        contentDescription = null,
                        tint = AppTheme.paddyGreen,
                        modifier = Modifier.size(20.dp)
                    )
                }
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.calculator_recommended_goal),
                            style = MaterialTheme.typography.bodyLarge,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = volumeUnit.format(recommendedGoalMl),
                            style = MaterialTheme.typography.headlineSmall,
                            fontWeight = FontWeight.Black,
                            color = AppTheme.paddyGreen
                        )
                    }

                    // Manual Override Toggle
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.calculator_custom_toggle),
                            style = MaterialTheme.typography.bodyMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Switch(
                            checked = useManualOverride,
                            onCheckedChange = { useManualOverride = it },
                            colors = SwitchDefaults.colors(
                                checkedThumbColor = AppTheme.paddyGreen,
                                checkedTrackColor = AppTheme.paddyGreen.copy(alpha = 0.3f)
                            )
                        )
                    }

                    if (useManualOverride) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = volumeUnit.format(customGoalMl),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold,
                                color = AppTheme.waterBlue
                            )
                        }

                        Slider(
                            value = customGoalMl.toFloat(),
                            onValueChange = {
                                val rounded = (it / 50f).roundToInt() * 50f
                                customGoalMl = rounded.toDouble()
                            },
                            valueRange = 1000f..4500f,
                            steps = 69,
                            colors = SliderDefaults.colors(
                                thumbColor = AppTheme.paddyGreen,
                                activeTrackColor = AppTheme.paddyGreen
                            )
                        )
                    }
                }
            }

            // Section 3: Disclaimer
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 8.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.Top
            ) {
                Icon(
                    imageVector = Icons.Default.Info,
                    contentDescription = null,
                    tint = AppTheme.riceGold,
                    modifier = Modifier.size(16.dp)
                )
                Text(
                    text = stringResource(R.string.calculator_disclaimer),
                    style = MaterialTheme.typography.bodySmall,
                    fontSize = 11.sp,
                    color = MaterialTheme.colorScheme.outline,
                    lineHeight = 16.sp
                )
            }

            Spacer(modifier = Modifier.height(24.dp))
        }
    }
}
