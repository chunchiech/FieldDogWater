package com.andy.fielddogwater.features.history

import android.app.Activity
import android.app.DatePickerDialog
import android.app.TimePickerDialog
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
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CalendarMonth
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Schedule
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.Timer
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.SheetState
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.ads.AdManager
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.domain.model.DrinkCategory
import com.andy.fielddogwater.domain.model.DrinkItem
import com.andy.fielddogwater.ui.components.PremiumBadge
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.theme.PaddyGreen
import kotlinx.coroutines.flow.MutableStateFlow
import java.time.LocalDate
import java.time.LocalTime
import java.time.ZoneId
import java.time.format.DateTimeFormatter
import java.util.Calendar

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RetroactiveAddSheet(
    viewModel: HistoryViewModel,
    onDismiss: () -> Unit,
    onNavigateToPremium: () -> Unit,
    initialTargetDate: LocalDate = LocalDate.now().minusDays(1),
    adManager: AdManager? = null,
    sheetState: SheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
) {
    val retroState by viewModel.retroState.collectAsState()
    val context = LocalContext.current

    var selectedDate by remember { mutableStateOf(initialTargetDate) }
    var selectedHour by remember { mutableStateOf(12) }
    var selectedMinute by remember { mutableStateOf(0) }

    var amountText by remember { mutableStateOf("250") }
    var noteText by remember { mutableStateOf("") }
    var selectedCategory by remember { mutableStateOf(DrinkCategory.WATER) }

    val presetDrinks = remember(context) { DrinkCatalog.getDrinks(context) }
    val customDrinks = retroState.customDrinks.map { custom ->
        DrinkItem(
            id = custom.id,
            name = custom.name,
            englishName = custom.name,
            iconKey = custom.icon,
            category = DrinkCategory.CUSTOM,
            hydrationFactor = custom.hydrationCoefficient,
            colorHex = "#AB47BC",
            isDefault = false,
            premiumRequired = false,
            description = ""
        )
    }

    val availableDrinks = remember(selectedCategory, presetDrinks, customDrinks) {
        if (selectedCategory == DrinkCategory.CUSTOM) {
            customDrinks
        } else {
            presetDrinks.filter { it.category == selectedCategory }
        }
    }

    var selectedDrink by remember {
        mutableStateOf(presetDrinks.firstOrNull { it.id == "water" } ?: presetDrinks.first())
    }

    val dateFormatter = remember { DateTimeFormatter.ofPattern("yyyy/MM/dd") }

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = MaterialTheme.colorScheme.surface
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 20.dp, vertical = 12.dp)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            // Header: Title & PRO Badge
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = stringResource(R.string.retroactive_sheet_title),
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.primary
                )

                if (retroState.isPro) {
                    PremiumBadge()
                }
            }

            // Cooldown & Rewarded Ad Section
            if (!retroState.canAddNewRecord) {
                Card(
                    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant),
                    shape = RoundedCornerShape(14.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(
                        modifier = Modifier.padding(14.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.Timer,
                                contentDescription = null,
                                tint = Color(0xFFFF9800),
                                modifier = Modifier.size(18.dp)
                            )
                            Text(
                                text = stringResource(R.string.cooldown_hydration_cooling_down, retroState.cooldownFormatted),
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.Bold,
                                color = MaterialTheme.colorScheme.onSurface
                            )
                        }

                        if (retroState.canWatchAdForExtraRecord) {
                            Text(
                                text = stringResource(R.string.cooldown_retroactive_ad_desc),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )

                            val isAdLoading by (adManager?.isAdLoading ?: MutableStateFlow(false)).collectAsState()
                            val isAdLoaded by (adManager?.isAdLoaded ?: MutableStateFlow(false)).collectAsState()
                            val canRequestAds = adManager?.canRequestAds ?: true
                            val lastError by (adManager?.lastErrorMessage ?: MutableStateFlow<String?>(null)).collectAsState()
                            val activity = LocalContext.current as? Activity

                            Button(
                                onClick = {
                                    if (activity != null && adManager != null) {
                                        if (!canRequestAds) {
                                            adManager.gatherPrivacyConsent(activity) { canReq ->
                                                if (canReq) adManager.loadRewardedAd()
                                            }
                                        } else if (isAdLoaded) {
                                            adManager.showRewardedAd(
                                                activity = activity,
                                                onUserEarnedReward = {
                                                    viewModel.claimAdRewardForExtraRecord()
                                                },
                                                onError = { /* noop */ }
                                            )
                                        } else {
                                            adManager.loadRewardedAd()
                                        }
                                    }
                                },
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(42.dp),
                                shape = RoundedCornerShape(10.dp),
                                colors = ButtonDefaults.buttonColors(
                                    containerColor = if (lastError != null && !isAdLoaded) Color(0xFFFF9800)
                                    else if (!canRequestAds) Color(0xFFFF9800)
                                    else AppTheme.waterBlue
                                )
                            ) {
                                if (isAdLoading) {
                                    CircularProgressIndicator(
                                        modifier = Modifier.size(18.dp),
                                        color = Color.White,
                                        strokeWidth = 2.dp
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(
                                        stringResource(R.string.cooldown_ad_loading),
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 14.sp
                                    )
                                } else if (!canRequestAds) {
                                    Text(
                                        stringResource(R.string.cooldown_ad_consent_needed),
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 14.sp
                                    )
                                } else if (lastError != null && !isAdLoaded) {
                                    Text(
                                        stringResource(R.string.cooldown_ad_retry),
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 14.sp
                                    )
                                } else {
                                    Icon(Icons.Default.PlayArrow, contentDescription = null, modifier = Modifier.size(18.dp))
                                    Spacer(modifier = Modifier.width(6.dp))
                                    Text(
                                        stringResource(R.string.cooldown_watch_ad_btn),
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 14.sp
                                    )
                                }
                            }
                        } else if (retroState.hasUsedAdBonus) {
                            Text(
                                text = stringResource(R.string.cooldown_retroactive_bonus_used),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            } else if (retroState.extraAdAllowance > 0) {
                Card(
                    colors = CardDefaults.cardColors(containerColor = Color(0xFF9C27B0).copy(alpha = 0.12f)),
                    shape = RoundedCornerShape(14.dp),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Row(
                        modifier = Modifier.padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.CardGiftcard,
                            contentDescription = null,
                            tint = Color(0xFF9C27B0),
                            modifier = Modifier.size(20.dp)
                        )
                        Text(
                            text = stringResource(R.string.cooldown_retroactive_bonus_ready),
                            style = MaterialTheme.typography.bodySmall,
                            fontWeight = FontWeight.SemiBold,
                            color = Color(0xFF9C27B0)
                        )
                    }
                }
            }

            // Section 1: Target Date & Time Row
            Card(
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant),
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    // Date picker trigger
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                val cal = Calendar.getInstance()
                                cal.set(selectedDate.year, selectedDate.monthValue - 1, selectedDate.dayOfMonth)
                                val datePicker = DatePickerDialog(
                                    context,
                                    { _, year, month, dayOfMonth ->
                                        val picked = LocalDate.of(year, month + 1, dayOfMonth)
                                        // Guard against picking today or future
                                        if (picked.isBefore(LocalDate.now())) {
                                            selectedDate = picked
                                        }
                                    },
                                    selectedDate.year,
                                    selectedDate.monthValue - 1,
                                    selectedDate.dayOfMonth
                                )
                                // Limit max date to yesterday
                                val yesterdayCal = Calendar.getInstance()
                                yesterdayCal.add(Calendar.DAY_OF_YEAR, -1)
                                datePicker.datePicker.maxDate = yesterdayCal.timeInMillis
                                datePicker.show()
                            },
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                imageVector = Icons.Default.CalendarMonth,
                                contentDescription = null,
                                tint = AppTheme.waterBlue
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Text(
                                text = stringResource(R.string.retroactive_date_label),
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Medium
                            )
                        }
                        Text(
                            text = selectedDate.format(dateFormatter),
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.waterBlue
                        )
                    }

                    // Time picker trigger
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable {
                                TimePickerDialog(
                                    context,
                                    { _, hourOfDay, minute ->
                                        selectedHour = hourOfDay
                                        selectedMinute = minute
                                    },
                                    selectedHour,
                                    selectedMinute,
                                    true
                                ).show()
                            },
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                imageVector = Icons.Default.Schedule,
                                contentDescription = null,
                                tint = AppTheme.waterBlue
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Text(
                                text = stringResource(R.string.record_time_only_label),
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Medium
                            )
                        }
                        Text(
                            text = String.format("%02d:%02d", selectedHour, selectedMinute),
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold,
                            color = AppTheme.waterBlue
                        )
                    }
                }
            }

            // Section 2: Amount & Quick Presets
            Text(
                text = stringResource(R.string.record_amount_label),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            OutlinedTextField(
                value = amountText,
                onValueChange = { amountText = it.filter { ch -> ch.isDigit() } },
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )

            LazyRow(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(listOf(150, 250, 350, 500, 750)) { preset ->
                    FilterChip(
                        selected = amountText == preset.toString(),
                        onClick = { amountText = preset.toString() },
                        label = { Text("$preset ml") }
                    )
                }
            }

            // Section 3: Beverage Category & Drink Selector
            val isEnglish = java.util.Locale.getDefault().language == "en"
            Text(
                text = stringResource(R.string.record_drink_type),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            LazyRow(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                items(DrinkCategory.entries) { cat ->
                    FilterChip(
                        selected = selectedCategory == cat,
                        onClick = { selectedCategory = cat },
                        label = { Text(cat.getDisplayTitle(isEnglish)) },
                        colors = FilterChipDefaults.filterChipColors(
                            selectedContainerColor = AppTheme.paddyGreen,
                            selectedLabelColor = Color.White
                        )
                    )
                }
            }

            // Drink List for selected category
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                if (availableDrinks.isEmpty()) {
                    Text(
                        text = if (selectedCategory == DrinkCategory.CUSTOM) stringResource(R.string.custom_drink_empty_list) else stringResource(R.string.custom_drink_empty_cat),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.outline
                    )
                } else {
                    availableDrinks.forEach { drink ->
                        val isSelected = selectedDrink.id == drink.id
                        val isLocked = drink.premiumRequired && !retroState.isPro

                        Card(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clickable {
                                    if (isLocked) {
                                        onNavigateToPremium()
                                    } else {
                                        selectedDrink = drink
                                    }
                                },
                            colors = CardDefaults.cardColors(
                                containerColor = if (isSelected)
                                    AppTheme.waterLight.copy(alpha = 0.5f)
                                else
                                    MaterialTheme.colorScheme.surfaceVariant
                            ),
                            shape = RoundedCornerShape(12.dp)
                        ) {
                            Row(
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .padding(horizontal = 14.dp, vertical = 10.dp),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Box(
                                        modifier = Modifier
                                            .size(36.dp)
                                            .clip(CircleShape)
                                            .background(AppTheme.waterBlue.copy(alpha = 0.15f)),
                                        contentAlignment = Alignment.Center
                                    ) {
                                        Icon(
                                            imageVector = Icons.Default.Star,
                                            contentDescription = null,
                                            tint = AppTheme.waterBlue,
                                            modifier = Modifier.size(20.dp)
                                        )
                                    }
                                    Spacer(modifier = Modifier.width(10.dp))
                                    Column {
                                        Row(verticalAlignment = Alignment.CenterVertically) {
                                            Text(
                                                text = drink.getDisplayName(isEnglish),
                                                style = MaterialTheme.typography.bodyMedium,
                                                fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium
                                            )
                                            if (isLocked) {
                                                Spacer(modifier = Modifier.width(4.dp))
                                                PremiumBadge()
                                            }
                                        }
                                        Text(
                                            text = stringResource(R.string.record_hydration_factor_format, (drink.hydrationFactor * 100).toInt()),
                                            style = MaterialTheme.typography.labelSmall,
                                            color = MaterialTheme.colorScheme.outline
                                        )
                                    }
                                }

                                if (isSelected) {
                                    Icon(
                                        imageVector = Icons.Default.Check,
                                        contentDescription = null,
                                        tint = AppTheme.waterBlue
                                    )
                                }
                            }
                        }
                    }
                }
            }

            // Section 4: Optional Note
            Text(
                text = stringResource(R.string.record_note_label),
                style = MaterialTheme.typography.titleMedium,
                fontWeight = FontWeight.Bold
            )

            OutlinedTextField(
                value = noteText,
                onValueChange = { noteText = it },
                placeholder = { Text(stringResource(R.string.record_note_placeholder)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )

            Spacer(modifier = Modifier.height(8.dp))

            // Action Buttons
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                TextButton(
                    onClick = onDismiss,
                    modifier = Modifier.weight(1f)
                ) {
                    Text(text = stringResource(R.string.btn_cancel))
                }

                Button(
                    onClick = {
                        val amount = amountText.toDoubleOrNull() ?: 0.0
                        if (amount > 0.0) {
                            val zone = ZoneId.systemDefault()
                            val localDateTime = selectedDate.atTime(LocalTime.of(selectedHour, selectedMinute))
                            val targetTimestamp = localDateTime.atZone(zone).toInstant().toEpochMilli()

                            viewModel.addRetroactiveRecord(
                                amountMl = amount,
                                drinkId = selectedDrink.id,
                                timestamp = targetTimestamp,
                                note = noteText.ifBlank { null },
                                onSuccess = onDismiss
                            )
                        }
                    },
                    enabled = !retroState.isSubmitting && retroState.canAddNewRecord && (amountText.toDoubleOrNull() ?: 0.0) > 0.0,
                    modifier = Modifier.weight(1f)
                ) {
                    Text(text = if (!retroState.canAddNewRecord) stringResource(R.string.cooldown_locked_label) else stringResource(R.string.btn_save_retroactive))
                }
            }

            Spacer(modifier = Modifier.height(16.dp))
        }
    }
}
