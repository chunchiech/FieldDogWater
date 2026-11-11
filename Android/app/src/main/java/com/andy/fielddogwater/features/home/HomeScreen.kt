package com.andy.fielddogwater.features.home

import android.content.Intent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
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
import androidx.compose.material.icons.filled.Alarm
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.CardGiftcard
import androidx.compose.material.icons.filled.Eco
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.LocalFireDepartment
import androidx.compose.material.icons.filled.Pets
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Timer
import androidx.compose.material.icons.filled.Tune
import androidx.compose.material.icons.automirrored.filled.VolumeUp
import androidx.compose.material.icons.filled.WaterDrop
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableDoubleStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.scale
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.catalog.FieldCatalog
import com.andy.fielddogwater.domain.model.DogMood
import com.andy.fielddogwater.domain.model.FieldStage
import com.andy.fielddogwater.domain.model.VolumeUnit
import com.andy.fielddogwater.features.dogs.DogReturnDialog
import com.andy.fielddogwater.features.dogs.EncounterAdoptDialog
import com.andy.fielddogwater.notifications.HydrationReminderManager
import com.andy.fielddogwater.ui.components.CountrysideHeaderCard
import com.andy.fielddogwater.ui.components.DogVisualView
import com.andy.fielddogwater.ui.components.DrinkSelectorBar
import com.andy.fielddogwater.ui.components.FieldVectorSceneView
import com.andy.fielddogwater.ui.components.GlassCard
import com.andy.fielddogwater.ui.components.PremiumBadge
import com.andy.fielddogwater.ui.components.WaterProgressCircleView
import com.andy.fielddogwater.ui.i18n.CatalogStrings
import com.andy.fielddogwater.ui.theme.AppTheme
import android.app.Activity
import com.andy.fielddogwater.ads.AdManager
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    viewModel: HomeViewModel,
    onNavigateToHistory: () -> Unit = {},
    onNavigateToDogs: () -> Unit = {},
    onNavigateToFields: () -> Unit = {},
    onNavigateToSettings: () -> Unit = {},
    onNavigateToPremium: () -> Unit = {},
    onNavigateToCustomDrinks: () -> Unit = {},
    adManager: AdManager? = null,
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    val coroutineScope = rememberCoroutineScope()

    val summary by viewModel.summaryState.collectAsState()
    val companionDog by viewModel.companionDogState.collectAsState()
    val returnAlertDog by viewModel.returnAlertDog.collectAsState()
    val encounterDog by viewModel.encounterDogState.collectAsState()
    val isAllDogsUnlocked by viewModel.isAllDogsUnlockedState.collectAsState()

    val userProfile by viewModel.userProfileState.collectAsState()
    val selectedFieldId by viewModel.selectedFieldIdState.collectAsState()
    val isProUnlocked by viewModel.isProUnlockedState.collectAsState()
    val dogUnlockProgress by viewModel.dogUnlockProgressState.collectAsState()
    val todayRecords by viewModel.todayRecordsState.collectAsState()
    val customDrinks by viewModel.customDrinksState.collectAsState()
    val volumeUnit by viewModel.volumeUnitState.collectAsState()
    val nextAchievementHint by viewModel.nextAchievementHintState.collectAsState()

    val canAddNewRecord by viewModel.canAddNewRecordState.collectAsState()
    val canWatchAdForExtraRecord by viewModel.canWatchAdForExtraRecordState.collectAsState()
    val cooldownFormatted by viewModel.cooldownFormattedState.collectAsState()
    val hasUsedAdBonus by viewModel.hasUsedAdBonusState.collectAsState()
    val extraAdAllowance by viewModel.extraAdAllowanceState.collectAsState()

    val isVoiceSpeaking by (viewModel.dogVoiceManager?.isSpeaking ?: kotlinx.coroutines.flow.MutableStateFlow(false)).collectAsState()
    val currentVoiceText by (viewModel.dogVoiceManager?.currentSpeechText ?: kotlinx.coroutines.flow.MutableStateFlow(null)).collectAsState()

    val currentField = remember(selectedFieldId, context) {
        FieldCatalog.field(context, selectedFieldId)
    }
    val currentFieldStage = remember(summary.progress) {
        FieldStage.fromProgress(summary.progress)
    }

    var selectedDrinkId by remember { mutableStateOf("water") }
    var selectedDrinkFactor by remember { mutableDoubleStateOf(1.0) }
    var showCustomAddSheet by remember { mutableStateOf(false) }

    // Dog tap spring interaction
    var isDogTapped by remember { mutableStateOf(false) }
    val dogScale by animateFloatAsState(
        targetValue = if (isDogTapped) 1.15f else 1.0f,
        animationSpec = spring(dampingRatio = 0.5f, stiffness = 400f),
        label = "dog_tap_scale"
    )
    var customDogTapDialogue by remember { mutableStateOf<String?>(null) }

    // Next Reminder string
    var nextReminderFormatted by remember { mutableStateOf("") }
    LaunchedEffect(Unit) {
        nextReminderFormatted = HydrationReminderManager.getNextReminderFormatted(context)
    }

    val datePattern = stringResource(R.string.home_date_format)
    val dateFormat = remember(datePattern) { SimpleDateFormat(datePattern, Locale.getDefault()) }
    val todayDateString = remember { dateFormat.format(Date()) }

    // iOS DogMood.from(progress): 6 bands
    val dogMood = when {
        summary.progress >= 1.0f -> DogMood.FULLY_HYDRATED
        summary.progress >= 0.80f -> DogMood.EXCITED
        summary.progress >= 0.60f -> DogMood.CHEERFUL
        summary.progress >= 0.40f -> DogMood.PLAYFUL
        summary.progress >= 0.20f -> DogMood.WAKING_UP
        else -> DogMood.THIRSTY
    }

    val speechText = when (dogMood) {
        DogMood.FULLY_HYDRATED -> stringResource(R.string.home_mood_fully_hydrated)
        DogMood.EXCITED -> stringResource(R.string.home_mood_excited)
        DogMood.CHEERFUL -> stringResource(R.string.home_mood_cheerful)
        DogMood.PLAYFUL -> stringResource(R.string.home_mood_playful)
        DogMood.WAKING_UP -> stringResource(R.string.home_mood_waking_up)
        else -> stringResource(R.string.home_mood_very_thirsty)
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

        // 1. Top Header (Date, App Title, Streak Capsule, Settings Button)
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
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Text(
                        text = stringResource(R.string.app_name),
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Black,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    if (isProUnlocked) {
                        PremiumBadge()
                    }
                }
            }

            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                // Streak Capsule
                val currentStreak = userProfile?.currentStreak ?: 0
                Box(
                    modifier = Modifier
                        .shadow(
                            elevation = 2.dp,
                            shape = CircleShape,
                            ambientColor = Color.Black.copy(alpha = 0.04f),
                            spotColor = Color.Black.copy(alpha = 0.04f)
                        )
                        .clip(CircleShape)
                        .background(MaterialTheme.colorScheme.surface)
                        .padding(horizontal = 12.dp, vertical = 7.dp)
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = Icons.Filled.LocalFireDepartment,
                            contentDescription = stringResource(R.string.home_streak_content_description),
                            tint = if (currentStreak > 0) Color(0xFFFF9800) else Color.Gray,
                            modifier = Modifier.size(16.dp)
                        )
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(
                            text = String.format(stringResource(R.string.unit_streak_days_format), currentStreak),
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                    }
                }

                // Settings Button
                Box(
                    modifier = Modifier
                        .size(36.dp)
                        .shadow(
                            elevation = 2.dp,
                            shape = CircleShape,
                            ambientColor = Color.Black.copy(alpha = 0.04f),
                            spotColor = Color.Black.copy(alpha = 0.04f)
                        )
                        .clip(CircleShape)
                        .background(MaterialTheme.colorScheme.surface)
                        .clickable(onClick = onNavigateToSettings),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = Icons.Default.Settings,
                        contentDescription = stringResource(R.string.main_tab_settings),
                        tint = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.size(18.dp)
                    )
                }
            }
        }

        // 2. Next Reminder Pill & Field Stage Indicator Bar (reminderAndStageBar)
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            // Next Reminder Pill
            Box(
                modifier = Modifier
                    .clip(RoundedCornerShape(16.dp))
                    .background(MaterialTheme.colorScheme.surface)
                    .border(1.dp, MaterialTheme.colorScheme.outlineVariant.copy(alpha = 0.4f), RoundedCornerShape(16.dp))
                    .clickable { onNavigateToSettings() }
                    .padding(horizontal = 12.dp, vertical = 6.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        imageVector = Icons.Default.Alarm,
                        contentDescription = null,
                        tint = AppTheme.riceGold,
                        modifier = Modifier.size(14.dp)
                    )
                    Spacer(modifier = Modifier.width(6.dp))
                    Text(
                        text = if (nextReminderFormatted.isNotEmpty()) nextReminderFormatted else stringResource(R.string.home_next_reminder_label),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.SemiBold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                }
            }

            // Field Stage Indicator Pill
            Box(
                modifier = Modifier
                    .clip(RoundedCornerShape(16.dp))
                    .background(AppTheme.freshSprout.copy(alpha = 0.15f))
                    .clickable { onNavigateToFields() }
                    .padding(horizontal = 12.dp, vertical = 6.dp)
            ) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Icon(
                        imageVector = Icons.Default.Eco,
                        contentDescription = null,
                        tint = AppTheme.paddyGreen,
                        modifier = Modifier.size(14.dp)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = stringResource(CatalogStrings.stageTitleRes(currentFieldStage)),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = AppTheme.paddyGreen
                    )
                }
            }
        }

        // 3. Scenic Field & Interactive Dog Hero (scenicFieldAndDogHero)
        companionDog?.let { dog ->
            val dogName = stringResource(CatalogStrings.dogNameRes(dog.id))
            Column(
                modifier = Modifier.fillMaxWidth(),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(200.dp)
                        .shadow(
                            elevation = 8.dp,
                            shape = RoundedCornerShape(24.dp),
                            ambientColor = Color.Black.copy(alpha = 0.08f),
                            spotColor = Color.Black.copy(alpha = 0.08f)
                        )
                        .clip(RoundedCornerShape(24.dp)),
                    contentAlignment = Alignment.BottomCenter
                ) {
                    // Panoramic Field Vector Backdrop
                    FieldVectorSceneView(
                        scene = currentField,
                        stage = currentFieldStage,
                        height = 200.dp,
                        modifier = Modifier.fillMaxSize()
                    )

                    // Interactive Dog & Dialogue Bubble inside the scene
                    Column(
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(6.dp),
                        modifier = Modifier.padding(bottom = 8.dp)
                    ) {
                        // Floating Speech Bubble
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(16.dp))
                                .background(MaterialTheme.colorScheme.surface.copy(alpha = 0.95f))
                                .border(1.dp, AppTheme.freshSprout.copy(alpha = 0.45f), RoundedCornerShape(16.dp))
                                .shadow(elevation = 3.dp, shape = RoundedCornerShape(16.dp))
                                .padding(horizontal = 14.dp, vertical = 6.dp)
                        ) {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(6.dp)
                            ) {
                                if (isVoiceSpeaking) {
                                    Icon(
                                        imageVector = Icons.AutoMirrored.Filled.VolumeUp,
                                        contentDescription = null,
                                        tint = AppTheme.paddyGreen,
                                        modifier = Modifier.size(16.dp)
                                    )
                                }
                                Text(
                                    text = currentVoiceText ?: customDogTapDialogue ?: speechText,
                                    style = MaterialTheme.typography.labelMedium,
                                    fontWeight = FontWeight.Bold,
                                    color = AppTheme.paddyGreen
                                )
                            }
                        }

                        // Interactive Dog Figure with spring bounce
                        Box(
                            modifier = Modifier
                                .scale(dogScale)
                                .clickable(
                                    interactionSource = remember { MutableInteractionSource() },
                                    indication = null
                                ) {
                                    isDogTapped = true
                                    viewModel.onDogTapped()
                                    val randomMsg = listOf(
                                        context.getString(R.string.dog_feedback_tail_wag, dogName),
                                        speechText,
                                        context.getString(R.string.dog_feedback_field_growing),
                                        context.getString(R.string.dog_feedback_great_job)
                                    ).random()
                                    customDogTapDialogue = randomMsg
                                    coroutineScope.launch {
                                        delay(300)
                                        isDogTapped = false
                                    }
                                    coroutineScope.launch {
                                        delay(3000)
                                        customDogTapDialogue = null
                                    }
                                }
                        ) {
                            DogVisualView(
                                dog = dog,
                                mood = dogMood,
                                size = 156.dp
                            )
                        }
                    }
                }

                // Dog Name · Current Field Name Subtitle
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Text(
                        text = dogName,
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                    Text(
                        text = "·",
                        style = MaterialTheme.typography.titleMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                    Text(
                        text = stringResource(CatalogStrings.fieldNameRes(currentField.id)),
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        }

        // 4. Next Dog Unlock Progress Card (Core Retention - Free Users only)
        if (!isProUnlocked && !isAllDogsUnlocked) {
            val progress = dogUnlockProgress.coerceIn(0, 3)
            val daysLeft = maxOf(1, 3 - progress)
            GlassCard(
                modifier = Modifier.fillMaxWidth(),
                cornerRadius = 18.dp,
                contentPadding = PaddingValues(horizontal = 14.dp, vertical = 12.dp)
            ) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Box(
                        modifier = Modifier
                            .size(40.dp)
                            .clip(CircleShape)
                            .background(AppTheme.riceGold.copy(alpha = 0.15f)),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.Pets,
                            contentDescription = null,
                            tint = AppTheme.riceGold,
                            modifier = Modifier.size(20.dp)
                        )
                    }

                    Column(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(3.dp)
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(6.dp)
                            ) {
                                Image(
                                    painter = painterResource(id = R.drawable.ic_apple_dog_companion),
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                                Text(
                                    text = stringResource(R.string.home_next_companion_text_only),
                                    style = MaterialTheme.typography.bodyMedium,
                                    fontWeight = FontWeight.Bold,
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                            }
                            Text(
                                text = "$progress / 3",
                                style = MaterialTheme.typography.bodyMedium,
                                fontWeight = FontWeight.Black,
                                color = AppTheme.paddyGreen
                            )
                        }

                        Text(
                            text = if (progress == 0)
                                stringResource(R.string.home_next_companion_subtitle_zero)
                            else
                                stringResource(R.string.home_next_companion_subtitle, daysLeft),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            maxLines = 1
                        )

                        // 3 Capsule progress indicator: ○ ○ ●
                        Row(
                            modifier = Modifier.fillMaxWidth().padding(top = 2.dp),
                            horizontalArrangement = Arrangement.spacedBy(6.dp)
                        ) {
                            for (i in 0 until 3) {
                                Box(
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(6.dp)
                                        .clip(RoundedCornerShape(3.dp))
                                        .background(
                                            if (i < progress) AppTheme.paddyGreen
                                            else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.12f)
                                        )
                                )
                            }
                        }

                        // Next Achievement Hint
                        nextAchievementHint?.let { hint ->
                            Row(
                                modifier = Modifier.fillMaxWidth().padding(top = 4.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(5.dp)
                            ) {
                                Icon(
                                    imageVector = Icons.Default.EmojiEvents,
                                    contentDescription = null,
                                    tint = AppTheme.riceGold,
                                    modifier = Modifier.size(10.dp)
                                )
                                val hintText = if (hint.arg != null) stringResource(hint.resId, hint.arg) else stringResource(hint.resId)
                                Text(
                                    text = hintText,
                                    fontSize = 11.sp,
                                    fontWeight = FontWeight.Medium,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                    maxLines = 1
                                )
                            }
                        }
                    }
                }
            }
        }

        // 5. Circular Water Progress Meter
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
                    size = 220.dp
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

        // 6. Share Today's Goal Button (when goal reached >= 100%)
        if (summary.progress >= 1.0f) {
            Button(
                onClick = {
                    val shareText = context.getString(
                        R.string.home_share_text,
                        summary.effectiveHydrationMl.toInt()
                    )
                    val sendIntent = Intent().apply {
                        action = Intent.ACTION_SEND
                        putExtra(Intent.EXTRA_TEXT, shareText)
                        type = "text/plain"
                    }
                    context.startActivity(
                        Intent.createChooser(sendIntent, context.getString(R.string.home_share_goal_button))
                    )
                },
                modifier = Modifier.fillMaxWidth().height(52.dp),
                shape = RoundedCornerShape(16.dp),
                colors = ButtonDefaults.buttonColors(containerColor = AppTheme.paddyGreen)
            ) {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.AutoAwesome,
                        contentDescription = null,
                        tint = AppTheme.riceGold,
                        modifier = Modifier.size(18.dp)
                    )
                    Icon(
                        imageVector = Icons.Default.Share,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(18.dp)
                    )
                    Text(
                        text = stringResource(R.string.home_share_goal_button),
                        style = MaterialTheme.typography.titleMedium,
                        fontWeight = FontWeight.Bold,
                        color = Color.White
                    )
                }
            }
        }

        // 7. Quick Drink Selector Bar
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

        // 7.5. Cooldown & Rewarded Ad Banner (Matching iOS HomeView.swift)
        if (canWatchAdForExtraRecord) {
            Card(
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant),
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(
                    modifier = Modifier.padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Default.Timer,
                            contentDescription = null,
                            tint = Color(0xFFFF9800),
                            modifier = Modifier.size(18.dp)
                        )
                        Spacer(modifier = Modifier.width(6.dp))
                        Text(
                            text = stringResource(R.string.cooldown_hydration_cooling_down, cooldownFormatted),
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.Bold
                        )
                    }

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
                            .height(44.dp),
                        shape = RoundedCornerShape(12.dp),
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
                            Text(stringResource(R.string.cooldown_ad_loading), fontWeight = FontWeight.Bold)
                        } else if (!canRequestAds) {
                            Text(stringResource(R.string.cooldown_ad_consent_needed), fontWeight = FontWeight.Bold)
                        } else if (lastError != null && !isAdLoaded) {
                            Text(stringResource(R.string.cooldown_ad_retry), fontWeight = FontWeight.Bold)
                        } else {
                            Icon(Icons.Default.PlayArrow, contentDescription = null, modifier = Modifier.size(18.dp))
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(stringResource(R.string.cooldown_watch_ad_btn), fontWeight = FontWeight.Bold)
                        }
                    }

                    Text(
                        text = stringResource(R.string.cooldown_watch_ad_desc),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        } else if (extraAdAllowance > 0) {
            Card(
                colors = CardDefaults.cardColors(containerColor = Color(0xFF9C27B0).copy(alpha = 0.10f)),
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(
                    modifier = Modifier.padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                imageVector = Icons.Default.CardGiftcard,
                                contentDescription = null,
                                tint = Color(0xFF9C27B0),
                                modifier = Modifier.size(18.dp)
                            )
                            Spacer(modifier = Modifier.width(6.dp))
                            Text(
                                text = stringResource(R.string.cooldown_bonus_ready),
                                style = MaterialTheme.typography.titleSmall,
                                fontWeight = FontWeight.Bold,
                                color = Color(0xFF9C27B0)
                            )
                        }
                        Text(
                            text = cooldownFormatted,
                            style = MaterialTheme.typography.labelMedium,
                            fontWeight = FontWeight.Bold,
                            color = Color(0xFFFF9800)
                        )
                    }
                    Text(
                        text = stringResource(R.string.cooldown_bonus_desc),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        } else if (hasUsedAdBonus && !canAddNewRecord) {
            Card(
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surfaceVariant),
                shape = RoundedCornerShape(16.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(
                    modifier = Modifier.padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Icon(
                            imageVector = Icons.Default.Timer,
                            contentDescription = null,
                            tint = Color(0xFFFF9800),
                            modifier = Modifier.size(18.dp)
                        )
                        Spacer(modifier = Modifier.width(6.dp))
                        Text(
                            text = stringResource(R.string.cooldown_hydration_cooling_down, cooldownFormatted),
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.Bold
                        )
                    }
                    Text(
                        text = stringResource(R.string.cooldown_bonus_used),
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        }

        // 8. Quick Add Action Grid (Single Row 4 Columns matching iOS quickAddActionGrid)
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            val unitStr = volumeUnit.symbol
            val isFlOz = volumeUnit == VolumeUnit.FL_OZ
            val preset1Ml = if (isFlOz) 240.0 else 250.0
            val preset1Label = if (isFlOz) "+8" else "+250"
            val preset2Ml = if (isFlOz) 350.0 else 350.0
            val preset2Label = if (isFlOz) "+12" else "+350"
            val preset3Ml = if (isFlOz) 480.0 else 500.0
            val preset3Label = if (isFlOz) "+16" else "+500"

            QuickAddPresetColButton(
                amountText = preset1Label,
                unitText = unitStr,
                modifier = Modifier.weight(1f),
                enabled = canAddNewRecord,
                cooldownFormatted = cooldownFormatted,
                onClick = {
                    viewModel.quickAddWater(
                        amountMl = preset1Ml,
                        drinkTypeId = selectedDrinkId,
                        hydrationFactor = selectedDrinkFactor
                    )
                }
            )

            QuickAddPresetColButton(
                amountText = preset2Label,
                unitText = unitStr,
                modifier = Modifier.weight(1f),
                enabled = canAddNewRecord,
                cooldownFormatted = cooldownFormatted,
                onClick = {
                    viewModel.quickAddWater(
                        amountMl = preset2Ml,
                        drinkTypeId = selectedDrinkId,
                        hydrationFactor = selectedDrinkFactor
                    )
                }
            )

            QuickAddPresetColButton(
                amountText = preset3Label,
                unitText = unitStr,
                modifier = Modifier.weight(1f),
                enabled = canAddNewRecord,
                cooldownFormatted = cooldownFormatted,
                onClick = {
                    viewModel.quickAddWater(
                        amountMl = preset3Ml,
                        drinkTypeId = selectedDrinkId,
                        hydrationFactor = selectedDrinkFactor
                    )
                }
            )

            // Custom Button (4th Column)
            Box(
                modifier = Modifier
                    .weight(1f)
                    .height(68.dp)
                    .shadow(
                        elevation = 2.dp,
                        shape = RoundedCornerShape(18.dp),
                        ambientColor = Color.Black.copy(alpha = 0.04f)
                    )
                    .clip(RoundedCornerShape(18.dp))
                    .background(MaterialTheme.colorScheme.surface)
                    .clickable { showCustomAddSheet = true },
                contentAlignment = Alignment.Center
            ) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Tune,
                        contentDescription = stringResource(R.string.home_btn_custom),
                        tint = MaterialTheme.colorScheme.onSurface,
                        modifier = Modifier.size(22.dp)
                    )
                    Text(
                        text = stringResource(R.string.home_btn_custom),
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = FontWeight.Bold,
                        color = MaterialTheme.colorScheme.onSurface
                    )
                }
            }
        }

        // 9. Today's Field Dynamic Status Card (todayStatusCard)
        CountrysideHeaderCard(
            title = stringResource(R.string.home_today_activity),
            subtitle = stringResource(R.string.home_today_records_count, todayRecords.size),
            icon = {
                Icon(
                    imageVector = Icons.Default.Eco,
                    contentDescription = null,
                    tint = AppTheme.paddyGreen,
                    modifier = Modifier.size(18.dp)
                )
            }
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                // Field Preview Header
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
                            text = stringResource(CatalogStrings.fieldNameRes(currentField.id)),
                            style = MaterialTheme.typography.bodyMedium,
                            fontWeight = FontWeight.Bold,
                            color = MaterialTheme.colorScheme.onSurface
                        )
                        Text(
                            text = stringResource(CatalogStrings.fieldDescRes(currentField.id)),
                            style = MaterialTheme.typography.labelSmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                    }

                    Spacer(modifier = Modifier.width(12.dp))

                    // Field Miniature Preview (90x60dp)
                    Box(
                        modifier = Modifier
                            .size(width = 90.dp, height = 60.dp)
                            .clip(RoundedCornerShape(12.dp))
                    ) {
                        FieldVectorSceneView(
                            scene = currentField,
                            stage = currentFieldStage,
                            height = 60.dp,
                            modifier = Modifier.fillMaxSize()
                        )
                    }
                }

                if (todayRecords.isNotEmpty()) {
                    HorizontalDivider()

                    // Recent 3 records
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        val timeFmt = SimpleDateFormat("HH:mm", Locale.getDefault())
                        todayRecords.take(3).forEach { record ->
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Icon(
                                    imageVector = Icons.Default.WaterDrop,
                                    contentDescription = null,
                                    tint = AppTheme.waterBlue,
                                    modifier = Modifier.size(16.dp)
                                )
                                Spacer(modifier = Modifier.width(8.dp))
                                val isEnglish = Locale.getDefault().language == "en"
                                val catalogDrink = remember(record.drinkTypeId) { DrinkCatalog.findDrinkById(record.drinkTypeId) }
                                val displayName = record.drinkName ?: catalogDrink?.getDisplayName(isEnglish) ?: stringResource(CatalogStrings.drinkNameRes(record.drinkTypeId))
                                Text(
                                    text = displayName,
                                    style = MaterialTheme.typography.bodySmall,
                                    fontWeight = FontWeight.Medium,
                                    color = MaterialTheme.colorScheme.onSurface
                                )
                                Spacer(modifier = Modifier.weight(1f))
                                Text(
                                    text = timeFmt.format(Date(record.timestamp)),
                                    style = MaterialTheme.typography.labelSmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                                Spacer(modifier = Modifier.width(12.dp))
                                Text(
                                    text = "+${record.amountMl.toInt()} ml",
                                    style = MaterialTheme.typography.bodySmall,
                                    fontWeight = FontWeight.Bold,
                                    color = AppTheme.waterBlue
                                )
                            }
                        }
                    }
                } else {
                    Text(
                        text = stringResource(R.string.home_no_records_today),
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.padding(vertical = 4.dp)
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(72.dp))
    }

    // QuickAddSheet Bottom Sheet
    if (showCustomAddSheet) {
        QuickAddSheet(
            customDrinks = customDrinks,
            onDismiss = { showCustomAddSheet = false },
            onConfirm = { amount, type, factor, note ->
                viewModel.quickAddWater(
                    amountMl = amount,
                    drinkTypeId = type,
                    hydrationFactor = factor,
                    note = note,
                    isQuickAdd = false
                )
                showCustomAddSheet = false
            },
            onOpenCustomDrinkEditor = {
                showCustomAddSheet = false
                onNavigateToCustomDrinks()
            },
            canAddNewRecord = canAddNewRecord,
            canWatchAdForExtraRecord = canWatchAdForExtraRecord,
            cooldownFormatted = cooldownFormatted,
            hasUsedAdBonus = hasUsedAdBonus,
            extraAdAllowance = extraAdAllowance,
            adManager = adManager,
            onClaimAdReward = {
                viewModel.claimAdRewardForExtraRecord()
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
private fun QuickAddPresetColButton(
    amountText: String,
    unitText: String,
    modifier: Modifier = Modifier,
    enabled: Boolean = true,
    cooldownFormatted: String? = null,
    onClick: () -> Unit
) {
    val isBlocked = !enabled
    Box(
        modifier = modifier
            .height(68.dp)
            .shadow(
                elevation = 2.dp,
                shape = RoundedCornerShape(18.dp),
                ambientColor = if (isBlocked) Color.Transparent else AppTheme.waterBlue.copy(alpha = 0.15f)
            )
            .clip(RoundedCornerShape(18.dp))
            .background(if (isBlocked) MaterialTheme.colorScheme.surfaceVariant.copy(alpha = 0.5f) else MaterialTheme.colorScheme.surface)
            .border(
                width = 1.dp,
                color = if (isBlocked) MaterialTheme.colorScheme.outline.copy(alpha = 0.2f) else AppTheme.waterBlue.copy(alpha = 0.20f),
                shape = RoundedCornerShape(18.dp)
            )
            .clickable(enabled = enabled, onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(2.dp)
        ) {
            if (isBlocked && cooldownFormatted != null) {
                Text(
                    text = cooldownFormatted,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Black,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = stringResource(R.string.cooldown_locked_label),
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Medium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.8f)
                )
            } else {
                Text(
                    text = amountText,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Black,
                    color = AppTheme.waterBlue
                )
                Text(
                    text = unitText,
                    style = MaterialTheme.typography.labelSmall,
                    fontWeight = FontWeight.Medium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
    }
}
