package com.andy.fielddogwater.features.onboarding

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.DirectionsRun
import androidx.compose.material.icons.filled.DirectionsWalk
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Remove
import androidx.compose.material.icons.filled.Weekend
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.HorizontalDivider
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
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.domain.calculator.HydrationCalculator
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.ui.components.AppButton
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.notifications.HydrationReminderManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.material3.Switch
import androidx.compose.ui.platform.LocalContext
import android.os.Build
import android.Manifest
import com.andy.fielddogwater.ui.i18n.CatalogStrings
import kotlin.math.roundToInt

@Composable
fun OnboardingScreen(
    viewModel: OnboardingViewModel,
    onCompleted: () -> Unit,
    modifier: Modifier = Modifier
) {
    val state by viewModel.uiState.collectAsState()
    val context = LocalContext.current

    val permissionLauncher = rememberLauncherForActivityResult(
        contract = ActivityResultContracts.RequestPermission()
    ) { isGranted ->
        HydrationReminderManager.setNotificationsEnabled(context, isGranted)
        if (isGranted) {
            HydrationReminderManager.scheduleAllReminders(
                context = context,
                dailyGoalMl = state.estimatedGoalMl
            )
        }
        viewModel.submitOnboarding(onCompleted)
    }

    val finishOnboardingWithNotifications = {
        if (state.enableNotifications) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                !HydrationReminderManager.hasNotificationPermission(context)
            ) {
                permissionLauncher.launch(Manifest.permission.POST_NOTIFICATIONS)
            } else {
                HydrationReminderManager.setNotificationsEnabled(context, true)
                HydrationReminderManager.scheduleAllReminders(
                    context = context,
                    dailyGoalMl = state.estimatedGoalMl
                )
                viewModel.submitOnboarding(onCompleted)
            }
        } else {
            HydrationReminderManager.setNotificationsEnabled(context, false)
            viewModel.submitOnboarding(onCompleted)
        }
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(horizontal = 24.dp, vertical = 16.dp),
        verticalArrangement = Arrangement.SpaceBetween
    ) {
        // Top Navigation & Step Indicator
        TopNavigationBar(
            currentStep = state.currentStep,
            onSkip = {
                HydrationReminderManager.scheduleAllReminders(context, dailyGoalMl = 2000.0)
                viewModel.finishWithDefaultGoal(onCompleted)
            }
        )

        // Step Content (Animated)
        Box(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
        ) {
            AnimatedContent(
                targetState = state.currentStep,
                transitionSpec = { fadeIn() togetherWith fadeOut() },
                label = "onboarding_step"
            ) { step ->
                when (step) {
                    0 -> Step1WeightView(
                        state = state,
                        onWeightChanged = { viewModel.onWeightChanged(it) },
                        onUnitChanged = { viewModel.onWeightUnitChanged(it) },
                        onSexChanged = { viewModel.onBiologicalSexChanged(it) },
                        onUseDefault = {
                            HydrationReminderManager.scheduleAllReminders(context, dailyGoalMl = 2000.0)
                            viewModel.finishWithDefaultGoal(onCompleted)
                        }
                    )
                    1 -> Step2ActivityView(
                        selectedActivity = state.activityLevel,
                        onSelectActivity = { viewModel.onActivityLevelChanged(it) }
                    )
                    2 -> Step3GoalView(
                        state = state,
                        onToggleEdit = { viewModel.toggleEditingGoal() },
                        onGoalChanged = { viewModel.onGoalChanged(it) },
                        onToggleNotifications = { viewModel.onToggleNotifications(it) }
                    )
                    3 -> Step4DogUnlockRulesView()
                    else -> Step1WeightView(
                        state = state,
                        onWeightChanged = { viewModel.onWeightChanged(it) },
                        onUnitChanged = { viewModel.onWeightUnitChanged(it) },
                        onSexChanged = { viewModel.onBiologicalSexChanged(it) },
                        onUseDefault = {
                            HydrationReminderManager.scheduleAllReminders(context, dailyGoalMl = 2000.0)
                            viewModel.finishWithDefaultGoal(onCompleted)
                        }
                    )
                }
            }
        }

        // Bottom Action Bar
        BottomActionBar(
            currentStep = state.currentStep,
            onBack = { viewModel.prevStep() },
            onNext = {
                if (state.currentStep < 3) {
                    viewModel.nextStep()
                } else {
                    finishOnboardingWithNotifications()
                }
            }
        )
    }
}

@Composable
private fun TopNavigationBar(
    currentStep: Int,
    onSkip: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(bottom = 12.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        // Step capsules (0 to 3)
        Row(
            modifier = Modifier.weight(1f),
            horizontalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            for (step in 0..3) {
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .height(5.dp)
                        .clip(CircleShape)
                        .background(
                            if (step <= currentStep) AppTheme.paddyGreen
                            else MaterialTheme.colorScheme.surfaceVariant
                        )
                )
            }
        }

        Spacer(modifier = Modifier.width(16.dp))

        TextButton(onClick = onSkip) {
            Text(
                text = stringResource(R.string.onb_skip),
                style = MaterialTheme.typography.labelLarge,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

@Composable
private fun Step1WeightView(
    state: OnboardingUiState,
    onWeightChanged: (Double) -> Unit,
    onUnitChanged: (WeightUnit) -> Unit,
    onSexChanged: (String) -> Unit,
    onUseDefault: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState()),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        // Wang Chai Avatar Header
        val context = androidx.compose.ui.platform.LocalContext.current
        val canLoadWelcome = androidx.compose.runtime.remember {
            try {
                context.resources.openRawResource(R.drawable.dog_onboarding_welcome).close()
                true
            } catch (_: Throwable) {
                false
            }
        }
        if (canLoadWelcome) {
            Image(
                painter = painterResource(id = R.drawable.dog_onboarding_welcome),
                contentDescription = stringResource(R.string.onb_welcome_dog_cd),
                modifier = Modifier
                    .size(96.dp)
                    .clip(RoundedCornerShape(22.dp))
            )
        } else {
            DogVisualView(
                dog = DogCatalog.littleWhiteDog,
                mood = DogMood.FULLY_HYDRATED,
                size = 96.dp
            )
        }

        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(
                text = stringResource(R.string.onb_setup_profile_title),
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Black,
                color = MaterialTheme.colorScheme.onSurface
            )
            Text(
                text = stringResource(R.string.onb_setup_profile_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }

        // Weight Input Card
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 20.dp
        ) {
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(14.dp)
            ) {
                // Unit Segmented Picker
                Row(
                    modifier = Modifier
                        .clip(RoundedCornerShape(12.dp))
                        .background(MaterialTheme.colorScheme.surfaceVariant)
                        .padding(3.dp),
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    WeightUnit.entries.forEach { unit ->
                        val isSelected = state.weightUnit == unit
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(10.dp))
                                .background(if (isSelected) Color.White else Color.Transparent)
                                .clickable { onUnitChanged(unit) }
                                .padding(horizontal = 20.dp, vertical = 6.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = stringResource(unit.displayNameRes),
                                style = MaterialTheme.typography.labelMedium,
                                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                                color = if (isSelected) AppTheme.paddyGreen else MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }

                // Weight Stepper & Display
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    IconButton(
                        onClick = { onWeightChanged(state.weightValue - 1.0) },
                        modifier = Modifier
                            .size(44.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.surfaceVariant)
                    ) {
                        Icon(Icons.Default.Remove, contentDescription = stringResource(R.string.onb_decrease_cd), tint = AppTheme.waterBlue)
                    }

                    Row(
                        verticalAlignment = Alignment.Bottom,
                        horizontalArrangement = Arrangement.spacedBy(4.dp)
                    ) {
                        Text(
                            text = "${state.weightValue.roundToInt()}",
                            fontSize = 44.sp,
                            fontWeight = FontWeight.Black,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = state.weightUnit.symbol,
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.padding(bottom = 6.dp)
                        )
                    }

                    IconButton(
                        onClick = { onWeightChanged(state.weightValue + 1.0) },
                        modifier = Modifier
                            .size(44.dp)
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.surfaceVariant)
                    ) {
                        Icon(Icons.Default.Add, contentDescription = stringResource(R.string.onb_increase_cd), tint = AppTheme.waterBlue)
                    }
                }

                // Slider
                val sliderRange = if (state.weightUnit == WeightUnit.KG) 30f..180f else 66f..400f
                Slider(
                    value = state.weightValue.toFloat(),
                    onValueChange = { onWeightChanged(it.toDouble()) },
                    valueRange = sliderRange,
                    colors = SliderDefaults.colors(
                        thumbColor = AppTheme.waterBlue,
                        activeTrackColor = AppTheme.waterBlue
                    )
                )
            }
        }

        // Biological Sex Selector
        Column(
            modifier = Modifier.fillMaxWidth(),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Text(
                text = stringResource(R.string.onb_sex_label),
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(start = 4.dp)
            )

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                val sexOptions = listOf(
                    "male" to R.string.onb_sex_male,
                    "female" to R.string.onb_sex_female,
                    "unspecified" to R.string.onb_sex_unspecified
                )
                sexOptions.forEachIndexed { index, (id, labelRes) ->
                    val isSelected = state.biologicalSex == id
                    // Give more weight to "Prefer Not to Say" (index 2) in English locale
                    val weight = if (index == 2) 1.2f else 1f
                    Box(
                        modifier = Modifier
                            .weight(weight)
                            .clip(RoundedCornerShape(12.dp))
                            .background(
                                if (isSelected) AppTheme.paddyGreen.copy(alpha = 0.15f)
                                else MaterialTheme.colorScheme.surfaceVariant
                            )
                            .border(
                                width = if (isSelected) 1.5.dp else 0.dp,
                                color = if (isSelected) AppTheme.paddyGreen else Color.Transparent,
                                shape = RoundedCornerShape(12.dp)
                            )
                            .clickable { onSexChanged(id) }
                            .padding(vertical = 10.dp, horizontal = 4.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = stringResource(labelRes),
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                            color = if (isSelected) AppTheme.paddyGreen else MaterialTheme.colorScheme.onSurface,
                            maxLines = 1,
                            softWrap = true,
                            overflow = TextOverflow.Ellipsis
                        )
                    }
                }
            }
        }

        TextButton(onClick = onUseDefault) {
            Text(
                text = stringResource(R.string.onb_use_default_goal),
                style = MaterialTheme.typography.bodySmall,
                color = AppTheme.waterBlue
            )
        }
    }
}

@Composable
private fun Step2ActivityView(
    selectedActivity: ActivityLevel,
    onSelectActivity: (ActivityLevel) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState()),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(
                text = stringResource(R.string.onb_activity_title),
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Black,
                color = MaterialTheme.colorScheme.onSurface
            )
            Text(
                text = stringResource(R.string.onb_activity_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }

        ActivityOptionCard(
            level = ActivityLevel.SEDENTARY,
            icon = Icons.Default.Weekend,
            iconColor = AppTheme.riceGold,
            isSelected = selectedActivity == ActivityLevel.SEDENTARY,
            onClick = { onSelectActivity(ActivityLevel.SEDENTARY) }
        )

        ActivityOptionCard(
            level = ActivityLevel.MODERATE,
            icon = Icons.Default.DirectionsWalk,
            iconColor = AppTheme.waterBlue,
            isSelected = selectedActivity == ActivityLevel.MODERATE,
            onClick = { onSelectActivity(ActivityLevel.MODERATE) }
        )

        ActivityOptionCard(
            level = ActivityLevel.VERY_ACTIVE,
            icon = Icons.Default.DirectionsRun,
            iconColor = AppTheme.paddyGreen,
            isSelected = selectedActivity == ActivityLevel.VERY_ACTIVE,
            onClick = { onSelectActivity(ActivityLevel.VERY_ACTIVE) }
        )
    }
}

@Composable
private fun ActivityOptionCard(
    level: ActivityLevel,
    icon: ImageVector,
    iconColor: Color,
    isSelected: Boolean,
    onClick: () -> Unit
) {
    GlassCard(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() }
            .then(
                if (isSelected) Modifier.border(2.dp, AppTheme.paddyGreen, RoundedCornerShape(20.dp))
                else Modifier
            ),
        cornerRadius = 20.dp
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(48.dp)
                    .clip(CircleShape)
                    .background(iconColor.copy(alpha = 0.15f)),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = icon,
                    contentDescription = null,
                    tint = iconColor,
                    modifier = Modifier.size(24.dp)
                )
            }

            Column(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = stringResource(CatalogStrings.activityTitleRes(level)),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    Text(
                        text = stringResource(R.string.onb_activity_factor, level.factorMlPerKg.toInt()),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = if (isSelected) AppTheme.paddyGreen else MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier
                            .clip(CircleShape)
                            .background(
                                if (isSelected) AppTheme.freshSprout.copy(alpha = 0.25f)
                                else MaterialTheme.colorScheme.surfaceVariant
                            )
                            .padding(horizontal = 8.dp, vertical = 2.dp)
                    )
                }
                Text(
                    text = stringResource(CatalogStrings.activityDescRes(level)),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
    }
}

@Composable
private fun Step3GoalView(
    state: OnboardingUiState,
    onToggleEdit: () -> Unit,
    onGoalChanged: (Double) -> Unit,
    onToggleNotifications: (Boolean) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState()),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        DogVisualView(
            dog = DogCatalog.littleWhiteDog,
            mood = DogMood.FULLY_HYDRATED,
            size = 84.dp
        )

        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(
                text = stringResource(R.string.onb_goal_title),
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Black,
                color = MaterialTheme.colorScheme.onSurface
            )
            Text(
                text = stringResource(R.string.onb_goal_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }

        // Recommended Goal Card
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 20.dp
        ) {
            Column(
                modifier = Modifier.fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                        Text(
                            text = stringResource(R.string.onb_recommended_goal_label),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = stringResource(R.string.onb_goal_ml, state.estimatedGoalMl.roundToInt()),
                            fontSize = 38.sp,
                            fontWeight = FontWeight.Black,
                            color = AppTheme.paddyGreen
                        )
                    }

                    IconButton(
                        onClick = onToggleEdit,
                        modifier = Modifier
                            .clip(CircleShape)
                            .background(MaterialTheme.colorScheme.surfaceVariant)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Edit,
                            contentDescription = stringResource(R.string.onb_edit_goal_cd),
                            tint = AppTheme.waterBlue
                        )
                    }
                }

                if (state.isEditingGoal) {
                    HorizontalDivider()
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        Text(
                            text = stringResource(R.string.onb_edit_goal_hint),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Slider(
                            value = state.estimatedGoalMl.toFloat(),
                            onValueChange = { onGoalChanged(it.toDouble()) },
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
        }

        // Reminders Card matching iOS
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 18.dp
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(14.dp)
                ) {
                    Image(
                        painter = painterResource(id = R.drawable.dog_reminder_alarm),
                        contentDescription = null,
                        modifier = Modifier
                            .size(44.dp)
                            .clip(RoundedCornerShape(12.dp))
                    )

                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(2.dp)
                    ) {
                        Text(
                            text = stringResource(R.string.onboarding_notifications_title),
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = stringResource(R.string.onboarding_notifications_subtitle),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    Switch(
                        checked = state.enableNotifications,
                        onCheckedChange = onToggleNotifications
                    )
                }

                Text(
                    text = stringResource(R.string.onboarding_notifications_settings_hint),
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.outline
                )
            }
        }
    }
}

@Composable
private fun Step4DogUnlockRulesView() {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState()),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Text(
                text = stringResource(R.string.onb_rules_title),
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Black,
                color = MaterialTheme.colorScheme.onSurface
            )
            Text(
                text = stringResource(R.string.onb_rules_subtitle),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                textAlign = TextAlign.Center
            )
        }

        // Free Players Card
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 20.dp
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = stringResource(R.string.onb_free_section_title),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    Text(
                        text = stringResource(R.string.onb_free_badge),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = AppTheme.paddyGreen,
                        maxLines = 1,
                        modifier = Modifier
                            .padding(horizontal = 8.dp, vertical = 2.dp)
                    )
                }

                HorizontalDivider()

                RuleBulletItem(
                    emoji = "🐶",
                    title = stringResource(R.string.onb_rule_dog_default_title),
                    desc = stringResource(R.string.onb_rule_dog_default_desc)
                )
                RuleBulletItem(
                    emoji = "💧",
                    title = stringResource(R.string.onb_rule_goal_title),
                    desc = stringResource(R.string.onb_rule_goal_desc)
                )
                RuleBulletItem(
                    emoji = "🏆",
                    title = stringResource(R.string.onb_rule_achievement_title),
                    desc = stringResource(R.string.onb_rule_achievement_desc)
                )
                RuleBulletItem(
                    emoji = "🔒",
                    title = stringResource(R.string.onb_rule_permanent_title),
                    desc = stringResource(R.string.onb_rule_permanent_desc)
                )
            }
        }

        // PRO Players Card
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = 20.dp
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = stringResource(R.string.onb_pro_section_title),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    Text(
                        text = stringResource(R.string.onb_pro_badge),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = Color(0xFFFF9800),
                        maxLines = 1,
                        modifier = Modifier
                            .padding(horizontal = 8.dp, vertical = 2.dp)
                    )
                }

                HorizontalDivider()

                RuleBulletItem(
                    emoji = "🐕",
                    title = stringResource(R.string.onb_pro_instant_title),
                    desc = stringResource(R.string.onb_pro_instant_desc)
                )
                RuleBulletItem(
                    emoji = "🌾",
                    title = stringResource(R.string.onb_pro_plan_title),
                    desc = stringResource(R.string.onb_pro_plan_desc)
                )
            }
        }

        Text(
            text = stringResource(HydrationCalculator.MEDICAL_DISCLAIMER_RES),
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.outline,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(horizontal = 8.dp)
        )
    }
}

@Composable
private fun RuleBulletItem(
    emoji: String,
    title: String,
    desc: String
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.spacedBy(10.dp),
        verticalAlignment = Alignment.Top
    ) {
        if (emoji == "🐕") {
            Image(
                painter = painterResource(id = R.drawable.ic_apple_dog_companion),
                contentDescription = null,
                modifier = Modifier.size(18.dp)
            )
        } else if (emoji == "🌾") {
            Image(
                painter = painterResource(id = R.drawable.ic_apple_rice_plant),
                contentDescription = null,
                modifier = Modifier.size(18.dp)
            )
        } else {
            Text(text = emoji, fontSize = 16.sp)
        }
        Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Bold,
                color = MaterialTheme.colorScheme.onSurface
            )
            Text(
                text = desc,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

@Composable
private fun BottomActionBar(
    currentStep: Int,
    onBack: () -> Unit,
    onNext: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(top = 16.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        if (currentStep > 0) {
            OutlinedButton(
                onClick = onBack,
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier.height(52.dp)
            ) {
                Text(text = stringResource(R.string.onb_back), style = MaterialTheme.typography.bodyLarge)
            }
        } else {
            Spacer(modifier = Modifier.width(1.dp))
        }

        AppButton(
            text = if (currentStep == 3) stringResource(R.string.onb_start) else stringResource(R.string.onb_next),
            onClick = onNext,
            modifier = Modifier.height(52.dp)
        )
    }
}
