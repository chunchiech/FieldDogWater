package com.andy.fielddogwater.features.home

import androidx.compose.animation.AnimatedVisibility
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
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.LocalFireDepartment
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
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
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.platform.LocalContext
import com.andy.fielddogwater.R
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.features.dogs.DogReturnDialog
import com.andy.fielddogwater.features.dogs.EncounterAdoptDialog
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.DrinkSelectorBar
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.components.WaterProgressCircleView
import com.andy.fielddogwater.ui.theme.AppTheme
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import com.andy.fielddogwater.ui.i18n.CatalogStrings

@Composable
fun HomeScreen(
    viewModel: HomeViewModel,
    onNavigateToHistory: () -> Unit = {},
    onNavigateToDogs: () -> Unit = {},
    onNavigateToPremium: () -> Unit = {},
    modifier: Modifier = Modifier
) {
    val summary by viewModel.summaryState.collectAsState()
    val companionDog by viewModel.companionDogState.collectAsState()
    val returnAlertDog by viewModel.returnAlertDog.collectAsState()
    val encounterDog by viewModel.encounterDogState.collectAsState()
    val isAllDogsUnlocked by viewModel.isAllDogsUnlockedState.collectAsState()

    var selectedDrinkId by remember { mutableStateOf("water") }
    var selectedDrinkFactor by remember { mutableDoubleStateOf(1.0) }
    var showCustomAmountDialog by remember { mutableStateOf(false) }
    var customAmountInput by remember { mutableStateOf("200") }

    val datePattern = stringResource(R.string.home_date_format)
    val dateFormat = remember(datePattern) { SimpleDateFormat(datePattern, Locale.getDefault()) }
    val todayDateString = remember { dateFormat.format(Date()) }

    // iOS DogMood.from(progress): 6 bands (HydrationViewModel.currentDogMood)
    val dogMood = when {
        summary.progress >= 1.0f -> DogMood.FULLY_HYDRATED
        summary.progress >= 0.80f -> DogMood.EXCITED
        summary.progress >= 0.60f -> DogMood.CHEERFUL
        summary.progress >= 0.40f -> DogMood.PLAYFUL
        summary.progress >= 0.20f -> DogMood.WAKING_UP
        else -> DogMood.THIRSTY
    }

    Column(
        modifier = modifier
            .fillMaxSize()
            .background(MaterialTheme.colorScheme.background)
            .padding(horizontal = 18.dp)
            .verticalScroll(rememberScrollState()),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(18.dp)
    ) {
        Spacer(modifier = Modifier.height(6.dp))

        // 1. Top Header (Date, App Title, Streak Capsule)
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text(
                    text = todayDateString,
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = stringResource(R.string.app_name),
                    style = MaterialTheme.typography.headlineMedium,
                    color = AppTheme.paddyGreen
                )
            }

            // Streak Capsule
            Box(
                modifier = Modifier
                    .clip(RoundedCornerShape(14.dp))
                    .background(AppTheme.riceGold.copy(alpha = 0.16f))
                    .border(1.dp, AppTheme.riceGold.copy(alpha = 0.4f), RoundedCornerShape(14.dp))
                    .padding(horizontal = 10.dp, vertical = 6.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        imageVector = Icons.Filled.LocalFireDepartment,
                        contentDescription = stringResource(R.string.home_streak_content_description),
                        tint = AppTheme.dogYellow,
                        modifier = Modifier.size(16.dp)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = stringResource(R.string.home_streak_badge),
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.Bold,
                        color = Color(0xFF8D5B05)
                    )
                }
            }
        }

        // 2. Companion Dog Scenic Hero Card
        companionDog?.let { dog ->
            GlassCard(
                modifier = Modifier.fillMaxWidth(),
                cornerRadius = AppTheme.cardRadius,
                backgroundColor = MaterialTheme.colorScheme.surface
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    // Procedural Vector Dog Mascot (or 3D Corgi)
                    DogVisualView(
                        dog = dog,
                        mood = dogMood,
                        size = 100.dp
                    )

                    Column(modifier = Modifier.weight(1f)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            // localized via CatalogStrings
                            Text(
                                text = stringResource(CatalogStrings.dogNameRes(dog.id)),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold
                            )
                            Spacer(modifier = Modifier.width(6.dp))
                            Box(
                                modifier = Modifier
                                    .clip(RoundedCornerShape(6.dp))
                                    .background(AppTheme.paddyGreen.copy(alpha = 0.15f))
                                    .padding(horizontal = 8.dp, vertical = 2.dp)
                                    .defaultMinSize(minWidth = 0.dp)
                            ) {
                                Text(
                                    text = stringResource(R.string.home_dog_badge_active),
                                    fontSize = 11.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = AppTheme.paddyGreen,
                                    maxLines = 1,
                                    softWrap = false,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }

                        Spacer(modifier = Modifier.height(4.dp))

                        // Speech Bubble dialogue
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(12.dp))
                                .background(AppTheme.waterLight.copy(alpha = 0.5f))
                                .padding(horizontal = 10.dp, vertical = 6.dp)
                        ) {
                            // iOS DogMood.dialogue (zh-Hant)
                            val speechText = when (dogMood) {
                                DogMood.FULLY_HYDRATED -> stringResource(R.string.home_mood_fully_hydrated)
                                DogMood.EXCITED -> stringResource(R.string.home_mood_excited)
                                DogMood.CHEERFUL -> stringResource(R.string.home_mood_cheerful)
                                DogMood.PLAYFUL -> stringResource(R.string.home_mood_playful)
                                DogMood.WAKING_UP -> stringResource(R.string.home_mood_waking_up)
                                else -> stringResource(R.string.home_mood_very_thirsty)
                            }
                            Text(
                                text = speechText,
                                style = MaterialTheme.typography.bodySmall,
                                color = AppTheme.waterDeep
                            )
                        }

                        Spacer(modifier = Modifier.height(4.dp))

                        Text(
                            text = stringResource(
                                R.string.home_dog_rarity_breed,
                                stringResource(CatalogStrings.dogRarityTitleRes(dog.rarity)),
                                stringResource(R.string.dog_breed_pastoral)
                            ),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }
                }
            }
        }

        // 3. Circular Water Progress Meter
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = AppTheme.cardRadius,
            backgroundColor = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier.fillMaxWidth(),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                WaterProgressCircleView(
                    progress = summary.progress,
                    currentMl = summary.effectiveHydrationMl,
                    goalMl = summary.dailyGoalMl,
                    size = 210.dp
                )

                Spacer(modifier = Modifier.height(14.dp))

                // Goal Achievement Banner or Remaining ml
                AnimatedVisibility(visible = summary.isGoalReached) {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(14.dp))
                            .background(AppTheme.freshSprout.copy(alpha = 0.2f))
                            .padding(vertical = 10.dp, horizontal = 14.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = if (isAllDogsUnlocked)
                                stringResource(R.string.home_celebration_all_dogs)
                            else
                                stringResource(R.string.home_celebration_goal),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.paddyGreen
                        )
                    }
                }

                if (!summary.isGoalReached) {
                    Text(
                        text = stringResource(R.string.home_remaining_format, summary.remainingMl.toInt()),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        }

        // 4. Drink Selector Bar — port of iOS HomeView.drinkSelectorBar
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = AppTheme.cardRadius,
            backgroundColor = MaterialTheme.colorScheme.surface
        ) {
            Column(modifier = Modifier.fillMaxWidth()) {
                Text(
                    text = stringResource(R.string.home_drink_section_header),
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.SemiBold
                )
                Spacer(modifier = Modifier.height(4.dp))
                val context = LocalContext.current
                DrinkSelectorBar(
                    drinks = DrinkCatalog.getDrinks(context),
                    selectedDrinkId = selectedDrinkId,
                    onDrinkSelected = { drink ->
                        selectedDrinkId = drink.id
                        selectedDrinkFactor = drink.hydrationFactor
                    }
                )
            }
        }

        // 5. Quick Add 2x2 Grid (+250, +350, +500, 自訂)
        GlassCard(
            modifier = Modifier.fillMaxWidth(),
            cornerRadius = AppTheme.cardRadius,
            backgroundColor = MaterialTheme.colorScheme.surface
        ) {
            Column(
                modifier = Modifier.fillMaxWidth(),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = stringResource(R.string.home_quick_add_title),
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.SemiBold
                    )
                    Text(
                        text = stringResource(R.string.home_quick_add_hint),
                        style = MaterialTheme.typography.labelSmall,
                        color = AppTheme.waterBlue
                    )
                }

                Spacer(modifier = Modifier.height(14.dp))

                // Row 1: +250ml & +350ml
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    QuickAddButton(
                        amountText = "+250 ml",
                        modifier = Modifier.weight(1f),
                        onClick = {
                            viewModel.quickAddWater(
                                amountMl = 250.0,
                                drinkTypeId = selectedDrinkId,
                                hydrationFactor = selectedDrinkFactor
                            )
                        }
                    )
                    QuickAddButton(
                        amountText = "+350 ml",
                        modifier = Modifier.weight(1f),
                        onClick = {
                            viewModel.quickAddWater(
                                amountMl = 350.0,
                                drinkTypeId = selectedDrinkId,
                                hydrationFactor = selectedDrinkFactor
                            )
                        }
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))

                // Row 2: +500ml & 自訂
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    QuickAddButton(
                        amountText = "+500 ml",
                        modifier = Modifier.weight(1f),
                        onClick = {
                            viewModel.quickAddWater(
                                amountMl = 500.0,
                                drinkTypeId = selectedDrinkId,
                                hydrationFactor = selectedDrinkFactor
                            )
                        }
                    )
                    QuickAddButton(
                        amountText = stringResource(R.string.home_btn_custom),
                        isCustom = true,
                        modifier = Modifier.weight(1f),
                        onClick = { showCustomAmountDialog = true }
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(24.dp))
    }

    // Custom Amount Dialog
    if (showCustomAmountDialog) {
        AlertDialog(
            onDismissRequest = { showCustomAmountDialog = false },
            title = {
                Text(text = stringResource(R.string.home_custom_amount_title), fontWeight = FontWeight.Bold)
            },
            text = {
                Column {
                    Text(text = stringResource(R.string.home_custom_amount_prompt), style = MaterialTheme.typography.bodyMedium)
                    Spacer(modifier = Modifier.height(8.dp))
                    OutlinedTextField(
                        value = customAmountInput,
                        onValueChange = { customAmountInput = it.filter { ch -> ch.isDigit() } },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth()
                    )
                }
            },
            confirmButton = {
                Button(
                    onClick = {
                        val amount = customAmountInput.toDoubleOrNull() ?: 200.0
                        if (amount > 0) {
                            viewModel.quickAddWater(
                                amountMl = amount,
                                drinkTypeId = selectedDrinkId,
                                hydrationFactor = selectedDrinkFactor
                            )
                        }
                        showCustomAmountDialog = false
                    }
                ) {
                    Text(stringResource(R.string.home_confirm_record))
                }
            },
            dismissButton = {
                TextButton(onClick = { showCustomAmountDialog = false }) {
                    Text(stringResource(R.string.common_cancel))
                }
            }
        )
    }

    // Return Alert Dialog (takes precedence over Encounter)
    returnAlertDog?.let { dog ->
        DogReturnDialog(
            dog = dog,
            onDismiss = { viewModel.dismissReturnAlert() }
        )
    }

    // Encounter / Adopt Dialog
    encounterDog?.let { dog ->
        EncounterAdoptDialog(
            dog = dog,
            onAdopt = { viewModel.adoptEncounteredDog() },
            onDismiss = { viewModel.dismissEncounterDialog() }
        )
    }
}

@Composable
private fun QuickAddButton(
    amountText: String,
    modifier: Modifier = Modifier,
    isCustom: Boolean = false,
    onClick: () -> Unit
) {
    Box(
        modifier = modifier
            .height(52.dp)
            .shadow(
                elevation = 2.dp,
                shape = RoundedCornerShape(14.dp),
                ambientColor = AppTheme.waterBlue.copy(alpha = 0.15f),
                spotColor = AppTheme.waterBlue.copy(alpha = 0.15f)
            )
            .clip(RoundedCornerShape(14.dp))
            .background(if (isCustom) AppTheme.riceGold.copy(alpha = 0.15f) else AppTheme.waterLight.copy(alpha = 0.6f))
            .border(
                width = 1.dp,
                color = if (isCustom) AppTheme.riceGold.copy(alpha = 0.4f) else AppTheme.waterBlue.copy(alpha = 0.25f),
                shape = RoundedCornerShape(14.dp)
            )
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Icon(
                imageVector = if (isCustom) Icons.Filled.Add else Icons.Filled.WaterDrop,
                contentDescription = null,
                tint = if (isCustom) AppTheme.dogYellow else AppTheme.waterBlue,
                modifier = Modifier.size(16.dp)
            )
            Spacer(modifier = Modifier.width(4.dp))
            Text(
                text = amountText,
                style = MaterialTheme.typography.titleSmall,
                fontWeight = FontWeight.Bold,
                color = if (isCustom) Color(0xFF6D4C41) else AppTheme.waterDeep
            )
        }
    }
}
