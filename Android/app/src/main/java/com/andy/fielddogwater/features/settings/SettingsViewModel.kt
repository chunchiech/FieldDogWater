package com.andy.fielddogwater.features.settings

import androidx.annotation.StringRes
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.billing.BillingConnectionStatus
import com.andy.fielddogwater.billing.BillingRepository
import com.andy.fielddogwater.data.local.entity.UserProfileEntity
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.calculator.HydrationCalculator
import com.andy.fielddogwater.domain.model.ActivityLevel
import com.andy.fielddogwater.domain.model.VolumeUnit
import com.andy.fielddogwater.domain.model.WeightUnit
import com.andy.fielddogwater.domain.pro.ProAccessProvider
import com.andy.fielddogwater.domain.usecase.ResetUserDataUseCase
import com.andy.fielddogwater.domain.usecase.UpdateDailyGoalUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.onStart
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

import android.content.Context
import com.andy.fielddogwater.notifications.HydrationReminderManager
import com.andy.fielddogwater.voice.DogVoiceEngineInfo
import com.andy.fielddogwater.voice.DogVoiceManager
import com.andy.fielddogwater.voice.DogVoiceRepository
import com.andy.fielddogwater.voice.DogVoiceSettings

sealed class RestoreResult {
    data object Success : RestoreResult()
    data object NoPurchases : RestoreResult()
    data class Error(val message: String? = null) : RestoreResult()
}

private data class RestoreState(
    val result: RestoreResult? = null,
    val isRestoring: Boolean = false,
    @StringRes val messageRes: Int? = null
)

data class ReminderState(
    val notificationsEnabled: Boolean = true,
    val startHour: Int = 8,
    val startMinute: Int = 0,
    val endHour: Int = 22,
    val endMinute: Int = 0,
    val intervalMinutes: Int = 120,
    val quietHoursEnabled: Boolean = true,
    val quietStartHour: Int = 22,
    val quietStartMinute: Int = 0,
    val quietEndHour: Int = 7,
    val quietEndMinute: Int = 0,
    val recommendedIntakeMl: Double = 250.0,
    val nextReminderFormatted: String = ""
)

data class SettingsUiState(
    val profile: UserProfileEntity? = null,
    val dailyGoalMl: Double = 2000.0,
    val weightKg: Double = 60.0,
    val activityLevel: ActivityLevel = ActivityLevel.MODERATE,
    val volumeUnit: VolumeUnit = VolumeUnit.ML,
    val weightUnit: WeightUnit = WeightUnit.KG,
    val isProUnlocked: Boolean = false,
    val hasActiveSubscription: Boolean = false,
    val isRestoring: Boolean = false,
    val restoreResult: RestoreResult? = null,
    @param:StringRes val restoreMessageRes: Int? = null,
    val reminders: ReminderState = ReminderState(),
    val isPrivacyOptionsRequired: Boolean = false,
    val voiceSettings: DogVoiceSettings = DogVoiceSettings.DEFAULT,
    val voiceEngineInfo: DogVoiceEngineInfo = DogVoiceEngineInfo(),
    val isVoiceSpeaking: Boolean = false
)

private data class BaseSettings(
    val profile: UserProfileEntity?,
    val isPro: Boolean,
    val entitlement: com.andy.fielddogwater.domain.model.ProEntitlement,
    val restoreState: RestoreState,
    val reminderState: ReminderState
)

private data class VoiceState(
    val settings: DogVoiceSettings,
    val engineInfo: DogVoiceEngineInfo,
    val isSpeaking: Boolean
)

class SettingsViewModel(
    private val userProfileRepository: UserProfileRepository,
    private val updateDailyGoalUseCase: UpdateDailyGoalUseCase,
    private val resetUserDataUseCase: ResetUserDataUseCase,
    private val billingRepository: BillingRepository,
    private val proAccessProvider: ProAccessProvider,
    private val adManager: com.andy.fielddogwater.ads.AdManager? = null,
    private val dogVoiceManager: DogVoiceManager? = null,
    private val dogVoiceRepository: DogVoiceRepository? = null
) : ViewModel() {

    private val _restoreState = MutableStateFlow(RestoreState())
    private val _reminderState = MutableStateFlow(ReminderState())

    private val baseFlow = combine(
        userProfileRepository.getUserProfileFlow().onStart {
            emit(userProfileRepository.getUserProfile())
        },
        proAccessProvider.isProFlow,
        billingRepository.entitlementFlow,
        _restoreState,
        _reminderState
    ) { profile, isPro, entitlement, restoreState, reminderState ->
        BaseSettings(profile, isPro, entitlement, restoreState, reminderState)
    }

    private val voiceFlow = combine(
        dogVoiceManager?.settings ?: MutableStateFlow(DogVoiceSettings.DEFAULT),
        dogVoiceManager?.engineInfo ?: MutableStateFlow(DogVoiceEngineInfo()),
        dogVoiceManager?.isSpeaking ?: MutableStateFlow(false)
    ) { voiceSettings, engineInfo, isSpeaking ->
        VoiceState(voiceSettings, engineInfo, isSpeaking)
    }

    val uiState: StateFlow<SettingsUiState> = combine(baseFlow, voiceFlow) { base, voice ->
        val profile = base.profile
        val goal = profile?.dailyGoalMl ?: 2000.0
        val weight = profile?.weightKg ?: 60.0
        val actLevel = ActivityLevel.entries.firstOrNull { it.id == profile?.activityLevel } ?: ActivityLevel.MODERATE
        val volUnit = VolumeUnit.fromId(profile?.volumeUnit ?: "ml")
        val wtUnit = WeightUnit.fromId(profile?.weightUnit ?: "kg")
        SettingsUiState(
            profile = profile,
            dailyGoalMl = goal,
            weightKg = weight,
            activityLevel = actLevel,
            volumeUnit = volUnit,
            weightUnit = wtUnit,
            isProUnlocked = base.isPro,
            hasActiveSubscription = base.entitlement.annualActive,
            isRestoring = base.restoreState.isRestoring,
            restoreResult = base.restoreState.result,
            restoreMessageRes = base.restoreState.messageRes,
            reminders = base.reminderState,
            isPrivacyOptionsRequired = adManager?.isPrivacyOptionsRequired ?: false,
            voiceSettings = voice.settings,
            voiceEngineInfo = voice.engineInfo,
            isVoiceSpeaking = voice.isSpeaking
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.Eagerly,
        initialValue = SettingsUiState()
    )

    fun updateDailyGoal(goalMl: Double) {
        val clamped = goalMl.coerceIn(500.0, 5000.0)
        viewModelScope.launch {
            updateDailyGoalUseCase(clamped)
        }
    }

    fun adjustGoalBy(delta: Double) {
        viewModelScope.launch {
            val currentGoal = userProfileRepository.getUserProfile().dailyGoalMl
            updateDailyGoal(currentGoal + delta)
        }
    }

    fun updateVolumeUnit(unit: VolumeUnit) {
        viewModelScope.launch {
            userProfileRepository.updateVolumeUnit(unit.id)
        }
    }

    fun updateWeightUnit(unit: WeightUnit) {
        viewModelScope.launch {
            userProfileRepository.updateWeightUnit(unit.id)
        }
    }

    fun updateActivityLevel(level: ActivityLevel) {
        viewModelScope.launch {
            val current = userProfileRepository.getUserProfile()
            userProfileRepository.saveUserProfile(current.copy(activityLevel = level.id))
        }
    }

    fun updateWeightAndActivity(
        weightKg: Double,
        weightUnit: WeightUnit,
        activityLevel: ActivityLevel,
        dailyGoalMl: Double
    ) {
        viewModelScope.launch {
            userProfileRepository.updateWeightAndActivity(
                weightKg = weightKg,
                weightUnit = weightUnit.id,
                activityLevel = activityLevel.id,
                dailyGoalMl = dailyGoalMl
            )
        }
    }

    fun recalculateRecommendedGoal(): Double {
        val current = uiState.value
        return HydrationCalculator.estimateDailyGoal(current.weightKg, current.activityLevel)
    }

    fun restorePurchases() {
        viewModelScope.launch {
            _restoreState.value = _restoreState.value.copy(isRestoring = true)
            val isConnected = billingRepository.connectionStatusFlow.value == BillingConnectionStatus.CONNECTED
            val ok = billingRepository.restorePurchases()
            val result = if (!ok && !isConnected) {
                RestoreResult.Error()
            } else if (proAccessProvider.isPro || billingRepository.currentEntitlement.isPremium) {
                RestoreResult.Success
            } else {
                RestoreResult.NoPurchases
            }
            _restoreState.value = _restoreState.value.copy(
                isRestoring = false,
                result = result
            )
        }
    }

    fun clearRestoreResult() {
        _restoreState.value = _restoreState.value.copy(result = null, messageRes = null)
    }

    fun resetAllData() {
        viewModelScope.launch {
            resetUserDataUseCase()
        }
    }

    fun formatVolume(ml: Double): String {
        return uiState.value.volumeUnit.format(ml)
    }

    fun formatWeight(kg: Double): String {
        return uiState.value.weightUnit.format(kg)
    }

    // --- Hydration Reminders Control ---

    fun refreshReminders(context: Context) {
        val (sH, sM) = HydrationReminderManager.getStartTime(context)
        val (eH, eM) = HydrationReminderManager.getEndTime(context)
        val (qSH, qSM) = HydrationReminderManager.getQuietStartTime(context)
        val (qEH, qEM) = HydrationReminderManager.getQuietEndTime(context)
        val enabled = HydrationReminderManager.isNotificationsEnabled(context)
        val interval = HydrationReminderManager.getIntervalMinutes(context)
        val quietEnabled = HydrationReminderManager.isQuietHoursEnabled(context)
        val intake = HydrationReminderManager.getRecommendedIntakeMl(context)
        val nextStr = HydrationReminderManager.getNextReminderFormatted(context)

        _reminderState.value = ReminderState(
            notificationsEnabled = enabled,
            startHour = sH,
            startMinute = sM,
            endHour = eH,
            endMinute = eM,
            intervalMinutes = interval,
            quietHoursEnabled = quietEnabled,
            quietStartHour = qSH,
            quietStartMinute = qSM,
            quietEndHour = qEH,
            quietEndMinute = qEM,
            recommendedIntakeMl = intake,
            nextReminderFormatted = nextStr
        )
    }

    fun setNotificationsEnabled(context: Context, enabled: Boolean) {
        HydrationReminderManager.setNotificationsEnabled(context, enabled)
        refreshReminders(context)
    }

    fun setStartTime(context: Context, hour: Int, minute: Int) {
        HydrationReminderManager.setStartTime(context, hour, minute)
        refreshReminders(context)
    }

    fun setEndTime(context: Context, hour: Int, minute: Int) {
        HydrationReminderManager.setEndTime(context, hour, minute)
        refreshReminders(context)
    }

    fun setIntervalMinutes(context: Context, minutes: Int) {
        HydrationReminderManager.setIntervalMinutes(context, minutes)
        refreshReminders(context)
    }

    fun setQuietHoursEnabled(context: Context, enabled: Boolean) {
        HydrationReminderManager.setQuietHoursEnabled(context, enabled)
        refreshReminders(context)
    }

    fun setQuietStartTime(context: Context, hour: Int, minute: Int) {
        HydrationReminderManager.setQuietStartTime(context, hour, minute)
        refreshReminders(context)
    }

    fun setQuietEndTime(context: Context, hour: Int, minute: Int) {
        HydrationReminderManager.setQuietEndTime(context, hour, minute)
        refreshReminders(context)
    }

    // --- Dog Voice Controls ---

    fun setVoiceEnabled(enabled: Boolean) {
        dogVoiceRepository?.updateEnabled(enabled)
        (dogVoiceManager as? com.andy.fielddogwater.voice.FakeDogVoiceManager)?.let {
            it.updateSettings(it.settings.value.copy(isEnabled = enabled))
        }
    }

    fun setVoiceVolume(volume: Float) {
        dogVoiceRepository?.updateVolume(volume)
        (dogVoiceManager as? com.andy.fielddogwater.voice.FakeDogVoiceManager)?.let {
            it.updateSettings(it.settings.value.copy(volume = volume.coerceIn(0.0f, 1.0f)))
        }
    }

    fun setVoiceSpeechRate(rate: Float) {
        dogVoiceRepository?.updateSpeechRate(rate)
        (dogVoiceManager as? com.andy.fielddogwater.voice.FakeDogVoiceManager)?.let {
            it.updateSettings(it.settings.value.copy(speechRate = rate.coerceIn(0.8f, 1.2f)))
        }
    }

    fun testVoice(dogName: String? = null) {
        dogVoiceManager?.testVoice(dogName)
    }

    fun testVoiceLine(lineId: String): Boolean {
        return dogVoiceManager?.testVoiceLine(lineId) ?: false
    }

    fun stopVoice() {
        dogVoiceManager?.stop()
    }
}
