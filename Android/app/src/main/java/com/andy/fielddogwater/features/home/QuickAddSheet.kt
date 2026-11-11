package com.andy.fielddogwater.features.home

import android.app.Activity
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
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
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.LocalCafe
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Timer
import androidx.compose.material.icons.filled.WaterDrop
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
import com.andy.fielddogwater.data.local.entity.CustomDrinkEntity
import com.andy.fielddogwater.ui.theme.AppTheme
import com.andy.fielddogwater.ui.theme.PaddyGreen
import kotlinx.coroutines.flow.MutableStateFlow

private data class DrinkOption(
    val id: String,
    val name: String,
    val englishName: String = "",
    val hydrationFactor: Double,
    val isCustom: Boolean = false
) {
    fun getDisplayName(isEnglish: Boolean = false): String {
        return if (isEnglish && englishName.isNotBlank()) englishName else name
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun QuickAddSheet(
    customDrinks: List<CustomDrinkEntity>,
    onDismiss: () -> Unit,
    onConfirm: (amountMl: Double, drinkTypeId: String, hydrationFactor: Double, note: String?) -> Unit,
    onOpenCustomDrinkEditor: () -> Unit,
    canAddNewRecord: Boolean = true,
    canWatchAdForExtraRecord: Boolean = false,
    cooldownFormatted: String = "00:00",
    hasUsedAdBonus: Boolean = false,
    extraAdAllowance: Int = 0,
    adManager: AdManager? = null,
    onClaimAdReward: () -> Unit = {},
    sheetState: SheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
) {
    var amountText by remember { mutableStateOf("250") }
    var noteText by remember { mutableStateOf("") }
    val isEnglish = remember { java.util.Locale.getDefault().language == "en" }

    val defaultOptions = listOf(
        DrinkOption("water", "白開水", "Water", 1.0),
        DrinkOption("lemon_water", "檸檬水", "Lemon Water", 1.0),
        DrinkOption("tea", "無糖茶", "Tea", 0.95),
        DrinkOption("black_tea", "紅茶", "Black Tea", 0.95),
        DrinkOption("coffee", "黑咖啡", "Black Coffee", 0.90)
    )

    val customOptions = customDrinks.map {
        DrinkOption(it.id, it.name, it.name, it.hydrationCoefficient, isCustom = true)
    }

    val allOptions = defaultOptions + customOptions
    var selectedDrink by remember { mutableStateOf(allOptions.first()) }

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
            // Header
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = stringResource(R.string.quick_add_title),
                    fontWeight = FontWeight.Bold,
                    fontSize = 20.sp,
                    color = MaterialTheme.colorScheme.onSurface
                )
                TextButton(onClick = onDismiss) {
                    Text(stringResource(R.string.btn_cancel), color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            }

            // Cooldown & Rewarded Ad Banner
            if (!canAddNewRecord) {
                Card(
                    shape = RoundedCornerShape(14.dp),
                    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant),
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
                                text = stringResource(R.string.cooldown_hydration_cooling_down, cooldownFormatted),
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.Bold
                            )
                        }

                        if (canWatchAdForExtraRecord) {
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
                                                onUserEarnedReward = onClaimAdReward,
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
                        } else if (hasUsedAdBonus) {
                            Text(
                                text = stringResource(R.string.cooldown_retroactive_bonus_used),
                                style = MaterialTheme.typography.bodySmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }
                }
            } else if (extraAdAllowance > 0) {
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

            // Amount Input & Presets
            Card(
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f)),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = stringResource(R.string.record_amount_label),
                        style = MaterialTheme.typography.labelLarge,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Spacer(modifier = Modifier.height(8.dp))
                    OutlinedTextField(
                        value = amountText,
                        onValueChange = { amountText = it.filter { ch -> ch.isDigit() } },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        singleLine = true,
                        modifier = Modifier.fillMaxWidth()
                    )

                    Spacer(modifier = Modifier.height(12.dp))
                    LazyRow(
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        items(listOf(150, 250, 350, 500, 750)) { preset ->
                            val isSelected = amountText == preset.toString()
                            Box(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(if (isSelected) AppTheme.waterBlue else MaterialTheme.colorScheme.surface)
                                    .clickable { amountText = preset.toString() }
                                    .padding(horizontal = 14.dp, vertical = 7.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = "$preset ml",
                                    color = if (isSelected) Color.White else MaterialTheme.colorScheme.onSurface,
                                    fontWeight = FontWeight.Medium,
                                    fontSize = 13.sp
                                )
                            }
                        }
                    }
                }
            }

            // Drink Selection
            Card(
                shape = RoundedCornerShape(16.dp),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f)),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text(
                            text = stringResource(R.string.record_drink_type),
                            style = MaterialTheme.typography.labelLarge,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        TextButton(onClick = onOpenCustomDrinkEditor) {
                            Icon(Icons.Default.Add, contentDescription = null, modifier = Modifier.size(16.dp))
                            Spacer(modifier = Modifier.width(4.dp))
                            Text(stringResource(R.string.quick_add_custom_drink_action), fontSize = 13.sp, color = PaddyGreen)
                        }
                    }

                    Spacer(modifier = Modifier.height(8.dp))
                    LazyRow(
                        horizontalArrangement = Arrangement.spacedBy(8.dp),
                        contentPadding = PaddingValues(horizontal = 2.dp)
                    ) {
                        items(allOptions) { opt ->
                            val isSelected = opt.id == selectedDrink.id
                            val customTag = if (opt.isCustom) " " + stringResource(R.string.quick_add_custom_tag) else ""
                            FilterChip(
                                selected = isSelected,
                                onClick = { selectedDrink = opt },
                                label = {
                                    Text(opt.getDisplayName(isEnglish) + customTag)
                                },
                                leadingIcon = {
                                    if (isSelected) {
                                        Icon(Icons.Default.Check, contentDescription = null, modifier = Modifier.size(16.dp))
                                    }
                                },
                                colors = FilterChipDefaults.filterChipColors(
                                    selectedContainerColor = if (opt.isCustom) PaddyGreen else AppTheme.waterBlue,
                                    selectedLabelColor = Color.White
                                )
                            )
                        }
                    }
                }
            }

            // Note (Optional)
            OutlinedTextField(
                value = noteText,
                onValueChange = { noteText = it },
                label = { Text(stringResource(R.string.record_note_label)) },
                placeholder = { Text(stringResource(R.string.record_note_placeholder)) },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )

            // Confirm Button
            Button(
                onClick = {
                    val amount = amountText.toDoubleOrNull() ?: 0.0
                    if (amount > 0 && canAddNewRecord) {
                        onConfirm(
                            amount,
                            selectedDrink.id,
                            selectedDrink.hydrationFactor,
                            noteText.ifBlank { null }
                        )
                        onDismiss()
                    }
                },
                enabled = canAddNewRecord && (amountText.toDoubleOrNull() ?: 0.0) > 0.0,
                modifier = Modifier
                    .fillMaxWidth()
                    .height(50.dp),
                shape = RoundedCornerShape(12.dp),
                colors = ButtonDefaults.buttonColors(containerColor = AppTheme.waterBlue)
            ) {
                Text(
                    text = if (canAddNewRecord) stringResource(R.string.quick_add_confirm) else stringResource(R.string.cooldown_hydration_cooling_down, cooldownFormatted),
                    fontWeight = FontWeight.Bold,
                    fontSize = 16.sp
                )
            }

            Spacer(modifier = Modifier.height(16.dp))
        }
    }
}
