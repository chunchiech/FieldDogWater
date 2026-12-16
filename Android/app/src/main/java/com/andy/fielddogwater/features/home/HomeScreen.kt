package com.andy.fielddogwater.features.home

import android.content.Intent
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.scaleIn
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.BorderStroke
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
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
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
import androidx.compose.material3.Surface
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
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.andy.fielddogwater.R
import com.andy.fielddogwater.catalog.DrinkCatalog
import com.andy.fielddogwater.catalog.FieldCatalog
import com.andy.fielddogwater.domain.model.CuteActionType
import com.andy.fielddogwater.domain.model.DogInteractionManager
import com.andy.fielddogwater.domain.model.DogInteractionState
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

    val isEnglish = remember(context) {
        val config = context.resources.configuration
        config.locales[0].language.equals("en", ignoreCase = true)
    }

    val interactionManager = remember { DogInteractionManager.getInstance() }
    val interactionState by interactionManager.currentState.collectAsState()

    // Dog tap spring interaction
    var isDogTapped by remember { mutableStateOf(false) }
    val dogScale by animateFloatAsState(
        targetValue = if (isDogTapped) 1.08f else 1.0f,
        animationSpec = spring(dampingRatio = 0.6f, stiffness = 400f),
        label = "dog_tap_scale"
    )
    var customDogTapDialogue by remember { mutableStateOf<String?>(null) }

    fun resetIdleTimer() {
        interactionManager.restartIdleSleepTimer()
    }

    fun triggerTapBounce() {
        isDogTapped = true
        coroutineScope.launch {
            delay(300)
            isDogTapped = false
        }
    }

    fun setCustomDialogue(text: String) {
        customDogTapDialogue = text
        coroutineScope.launch {
            delay(3200)
            if (customDogTapDialogue == text) {
                customDogTapDialogue = null
            }
        }
    }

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
            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Text(
                    text = todayDateString,
                    style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Medium),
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

            fun checkWakeUp(): Boolean {
                if (interactionManager.isSleeping) {
                    interactionManager.wakeUp()
                    val wakeMsg = if (isEnglish) {
                        "$dogName stretches and wakes up with a happy wag! ☀️🐾"
                    } else {
                        "$dogName 伸個懶腰醒來了，開心地搖搖尾巴！☀️🐾"
                    }
                    setCustomDialogue(wakeMsg)
                    return true
                }
                return false
            }

            fun handleHeadTapped() {
                resetIdleTimer()
                triggerTapBounce()
                val wokeUp = checkWakeUp()
                interactionManager.petHead()
                viewModel.onDogTapped()
                if (!wokeUp) {
                    val dialogue = if (isEnglish) {
                        listOf(
                            "$dogName nuzzles into your palm happily! 💕",
                            "Woof woof! I love you, master! 🐾",
                            "$dogName tilts its head and winks at you! ✨"
                        ).random()
                    } else {
                        listOf(
                            "$dogName 舒服地蹭著你的手心！💕",
                            "汪汪～最喜歡主人了！🐾",
                            "$dogName 歪著頭對你撒嬌！✨"
                        ).random()
                    }
                    setCustomDialogue(dialogue)
                }
            }

            fun handleEarsTapped() {
                resetIdleTimer()
                triggerTapBounce()
                val wokeUp = checkWakeUp()
                interactionManager.petEars()
                viewModel.dogVoiceManager?.speakLine("by_petting_04")
                if (!wokeUp) {
                    val dialogue = if (isEnglish) {
                        "$dogName's soft ears twitch playfully! 🐾✨"
                    } else {
                        "$dogName 輕輕抖了抖耳朵，軟呼呼的好舒服！🐾✨"
                    }
                    setCustomDialogue(dialogue)
                }
            }

            fun handleBodyTapped() {
                resetIdleTimer()
                triggerTapBounce()
                val wokeUp = checkWakeUp()
                val action = interactionManager.petBody()
                when (action) {
                    CuteActionType.BOUNCE -> viewModel.dogVoiceManager?.speakLine("by_petting_09")
                    CuteActionType.PLAYFUL_WIGGLE -> viewModel.dogVoiceManager?.speakLine("by_petting_05")
                    CuteActionType.GENTLE_STRETCH -> viewModel.onDogTapped()
                }
                if (!wokeUp) {
                    val dialogue = if (isEnglish) {
                        when (action) {
                            CuteActionType.BOUNCE -> "$dogName does an excited happy bounce! 🐶"
                            CuteActionType.PLAYFUL_WIGGLE -> "$dogName wiggles tail and hips playfully! 🐾"
                            CuteActionType.GENTLE_STRETCH -> "$dogName stretches out, ready for good water! 🌾"
                        }
                    } else {
                        when (action) {
                            CuteActionType.BOUNCE -> "$dogName 開心地原地小跳躍！🐶"
                            CuteActionType.PLAYFUL_WIGGLE -> "$dogName 搖頭晃腦、扭動屁股！🐾"
                            CuteActionType.GENTLE_STRETCH -> "$dogName 伸了個舒服的懶腰！🌾"
                        }
                    }
                    setCustomDialogue(dialogue)
                }
            }

            fun handleBellyTapped() {
                resetIdleTimer()
                triggerTapBounce()
                val wokeUp = checkWakeUp()
                val isRoll = interactionManager.petBelly()
                if (isRoll) {
                    viewModel.dogVoiceManager?.speakLine("by_petting_07")
                    if (!wokeUp) {
                        val dialogue = if (isEnglish) {
                            "$dogName happily rolls over and shows its belly! 💕🐾"
                        } else {
                            "$dogName 舒服地翻開肚肚，對你完全信任撒嬌！💕🐾"
                        }
                        setCustomDialogue(dialogue)
                    }
                } else {
                    viewModel.dogVoiceManager?.speakLine("by_petting_01")
                    if (!wokeUp) {
                        val dialogue = if (isEnglish) {
                            "$dogName leans back, enjoying your gentle belly rub! ✨"
                        } else {
                            "$dogName 抬起小爪爪，開心地享受摸肚肚！✨"
                        }
                        setCustomDialogue(dialogue)
                    }
                }
            }

            fun handleContinuousPetting() {
                resetIdleTimer()
                triggerTapBounce()
                val wokeUp = checkWakeUp()
                interactionManager.triggerContinuousPetting()
                viewModel.dogVoiceManager?.speakLine("by_petting_03")
                if (!wokeUp) {
                    val dialogue = if (isEnglish) {
                        "$dogName is completely mesmerized by your gentle petting! ✨💕"
                    } else {
                        "$dogName 被摸得陶醉瞇起眼睛，舒服極了～✨💕"
                    }
                    setCustomDialogue(dialogue)
                }
            }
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
                        verticalArrangement = Arrangement.spacedBy(4.dp),
                        modifier = Modifier.padding(bottom = 8.dp)
                    ) {
                        // Floating Speech Bubble (Warm milky-white translucent card with subtle shadow)
                        val dialogueContent = currentVoiceText ?: customDogTapDialogue ?: speechText
                        AnimatedContent(
                            targetState = dialogueContent,
                            transitionSpec = {
                                (fadeIn(animationSpec = tween(220)) + scaleIn(initialScale = 0.95f, animationSpec = tween(220)))
                                    .togetherWith(fadeOut(animationSpec = tween(180)))
                            },
                            label = "dog_dialogue_transition"
                        ) { targetText ->
                            Surface(
                                shape = RoundedCornerShape(16.dp),
                                color = Color(0xF6FDFBF7), // Warm milky-white (~96% opacity)
                                border = BorderStroke(1.dp, Color(0x35389459)), // Refined soft paddy-green border
                                shadowElevation = 4.dp,
                                tonalElevation = 0.dp,
                                modifier = Modifier
                                    .padding(horizontal = 16.dp)
                                    .widthIn(min = 60.dp, max = 310.dp)
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.Center,
                                    modifier = Modifier.padding(horizontal = 14.dp, vertical = 7.dp)
                                ) {
                                    if (isVoiceSpeaking) {
                                        Icon(
                                            imageVector = Icons.AutoMirrored.Filled.VolumeUp,
                                            contentDescription = null,
                                            tint = AppTheme.paddyGreen,
                                            modifier = Modifier.size(16.dp)
                                        )
                                        Spacer(modifier = Modifier.width(6.dp))
                                    }
                                    Text(
                                        text = targetText,
                                        style = MaterialTheme.typography.labelMedium.copy(
                                            fontSize = 13.sp,
                                            lineHeight = 17.sp,
                                            fontWeight = FontWeight.SemiBold
                                        ),
                                        color = Color(0xFF2C2A29), // Warm dark charcoal/brown
                                        maxLines = 2,
                                        overflow = TextOverflow.Ellipsis,
                                        textAlign = TextAlign.Center,
                                        modifier = Modifier.weight(1f, fill = false)
                                    )
                                }
                            }
                        }

                        // Interactive Dog Figure with partitioned touch zones & spring bounce
                        Box(
                            modifier = Modifier
                                .size(140.dp)
                                .scale(dogScale),
                            contentAlignment = Alignment.Center
                        ) {
                            DogVisualView(
                                dog = dog,
                                mood = dogMood,
                                size = 140.dp,
                                interactionState = interactionState
                            )

                            // Partitioned Touch Hitboxes (iOS 1:1 Parity):
                            // Top row (height 48dp): Left Ear (38dp), Head (64dp), Right Ear (38dp)
                            // Middle row (height 44dp): Body (140dp x 44dp)
                            // Bottom row (height 48dp): Belly & Paws (140dp x 48dp)
                            Column(
                                modifier = Modifier.size(140.dp)
                            ) {
                                Row(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(48.dp)
                                ) {
                                    Box(
                                        modifier = Modifier
                                            .width(38.dp)
                                            .fillMaxHeight()
                                            .clickable(
                                                interactionSource = remember { MutableInteractionSource() },
                                                indication = null
                                            ) { handleEarsTapped() }
                                            .semantics {
                                                contentDescription = if (isEnglish) "Puppy Left Ear (Touch)" else "大黃左耳（摸摸）"
                                            }
                                    )
                                    Box(
                                        modifier = Modifier
                                            .width(64.dp)
                                            .fillMaxHeight()
                                            .clickable(
                                                interactionSource = remember { MutableInteractionSource() },
                                                indication = null
                                            ) { handleHeadTapped() }
                                            .semantics {
                                                contentDescription = if (isEnglish) "Puppy Head (Pet)" else "大黃頭部（撫摸撒嬌）"
                                            }
                                    )
                                    Box(
                                        modifier = Modifier
                                            .width(38.dp)
                                            .fillMaxHeight()
                                            .clickable(
                                                interactionSource = remember { MutableInteractionSource() },
                                                indication = null
                                            ) { handleEarsTapped() }
                                            .semantics {
                                                contentDescription = if (isEnglish) "Puppy Right Ear (Touch)" else "大黃右耳（摸摸）"
                                            }
                                    )
                                }

                                Box(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(44.dp)
                                        .clickable(
                                            interactionSource = remember { MutableInteractionSource() },
                                            indication = null
                                        ) { handleBodyTapped() }
                                        .semantics {
                                            contentDescription = if (isEnglish) "Puppy Body (Play)" else "大黃身體（可愛互動）"
                                        }
                                )

                                Box(
                                    modifier = Modifier
                                        .fillMaxWidth()
                                        .height(48.dp)
                                        .clickable(
                                            interactionSource = remember { MutableInteractionSource() },
                                            indication = null
                                        ) { handleBellyTapped() }
                                        .semantics {
                                            contentDescription = if (isEnglish) "Puppy Belly (Rub / Roll)" else "大黃肚子（摸肚翻肚）"
                                        }
                                )
                            }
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
