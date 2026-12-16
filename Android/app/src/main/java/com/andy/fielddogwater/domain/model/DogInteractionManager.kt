package com.andy.fielddogwater.domain.model

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlin.random.Random

/**
 * Unified central manager for Da Huang (大黃) virtual pet interaction, state machine,
 * and gesture handling.
 * 1:1 port of iOS `DogInteractionManager.swift`.
 */
class DogInteractionManager(
    private val coroutineScope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
) {
    companion object {
        const val IDLE_SLEEP_THRESHOLD_MS = 25_000L // Auto-sleep after 25s of inactivity
        const val COMBO_RESET_DELAY_MS = 1_600L     // Reset combo after 1.6s of inactivity

        @Volatile
        private var instance: DogInteractionManager? = null

        fun getInstance(
            coroutineScope: CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
        ): DogInteractionManager {
            return instance ?: synchronized(this) {
                instance ?: DogInteractionManager(coroutineScope).also { instance = it }
            }
        }

        fun setInstanceForTesting(testManager: DogInteractionManager?) {
            instance?.pauseForBackground()
            instance = testManager
        }
    }

    private val _currentState = MutableStateFlow<DogInteractionState>(DogInteractionState.Idle)
    val currentState: StateFlow<DogInteractionState> = _currentState.asStateFlow()

    private val _consecutivePetCount = MutableStateFlow(0)
    val consecutivePetCount: StateFlow<Int> = _consecutivePetCount.asStateFlow()

    var lastPettingType: PettingType? = null
        private set

    var lastBodyAction: CuteActionType? = null
        private set

    var isAnimationEnabled: Boolean = true

    val isSleeping: Boolean
        get() = _currentState.value is DogInteractionState.Sleeping

    /**
     * Optional listener for interaction triggers (e.g. for voice manager or analytics).
     */
    var onInteractionTriggered: ((DogInteractionState) -> Unit)? = null

    private var autoReturnJob: Job? = null
    private var idleSleepJob: Job? = null
    private var consecutivePetResetJob: Job? = null

    init {
        restartIdleSleepTimer()
    }

    /**
     * Requests a transition to [nextState]. Respects priority hierarchy and manages auto-return.
     */
    fun requestTransition(nextState: DogInteractionState, force: Boolean = false): Boolean {
        if (!isAnimationEnabled && nextState !is DogInteractionState.Idle) {
            return false
        }

        val current = _currentState.value
        if (!force && !current.canTransition(nextState)) {
            return false
        }

        autoReturnJob?.cancel()
        autoReturnJob = null

        _currentState.value = nextState
        restartIdleSleepTimer()

        onInteractionTriggered?.invoke(nextState)

        val duration = nextState.autoReturnDurationMillis
        if (duration != null) {
            autoReturnJob = coroutineScope.launch {
                delay(duration)
                if (_currentState.value == nextState) {
                    _currentState.value = DogInteractionState.Idle
                }
            }
        }

        return true
    }

    /**
     * User touches Da Huang's head (摸頭)
     */
    fun petHead() {
        incrementConsecutivePet()
        if (_consecutivePetCount.value >= 4) {
            triggerContinuousPetting()
            return
        }

        lastPettingType = PettingType.Head
        requestTransition(DogInteractionState.Petting(PettingType.Head))
    }

    /**
     * User touches Da Huang's ears (摸耳朵)
     */
    fun petEars() {
        incrementConsecutivePet()
        lastPettingType = PettingType.Ears
        requestTransition(DogInteractionState.Petting(PettingType.Ears))
    }

    /**
     * User touches Da Huang's body (摸身體) with anti-repeat randomization
     */
    fun petBody(): CuteActionType {
        incrementConsecutivePet()

        val allActions = CuteActionType.values()
        val candidate = allActions.filter { it != lastBodyAction }.randomOrNull() ?: CuteActionType.BOUNCE
        lastBodyAction = candidate

        lastPettingType = PettingType.Body(candidate)
        requestTransition(DogInteractionState.Petting(PettingType.Body(candidate)))
        return candidate
    }

    /**
     * User touches Da Huang's belly (摸肚子 / 翻肚)
     */
    fun petBelly(): Boolean {
        incrementConsecutivePet()

        val isRoll = _consecutivePetCount.value >= 2 || Random.nextDouble() < 0.45
        if (isRoll) {
            triggerBellyRoll()
        } else {
            lastPettingType = PettingType.Belly
            requestTransition(DogInteractionState.Petting(PettingType.Belly))
        }
        return isRoll
    }

    /**
     * User performs continuous petting gesture (連續撫摸陶醉)
     */
    fun triggerContinuousPetting() {
        lastPettingType = PettingType.Continuous
        requestTransition(DogInteractionState.Petting(PettingType.Continuous), force = true)
    }

    /**
     * Triggers Da Huang's belly roll (翻肚)
     */
    fun triggerBellyRoll() {
        lastPettingType = PettingType.BellyRoll
        requestTransition(DogInteractionState.Petting(PettingType.BellyRoll))
    }

    /**
     * Triggers Da Huang's nuzzle gesture (蹭蹭)
     */
    fun triggerNuzzle() {
        lastPettingType = PettingType.Nuzzle
        requestTransition(DogInteractionState.Petting(PettingType.Nuzzle))
    }

    /**
     * Triggers happy drinking jump (喝水成功)
     */
    fun triggerDrinkingSuccess() {
        _consecutivePetCount.value = 0
        requestTransition(DogInteractionState.Drinking, force = true)
    }

    /**
     * Triggers celebration goal animation (目標達成慶祝)
     */
    fun triggerGoalCelebration() {
        _consecutivePetCount.value = 0
        requestTransition(DogInteractionState.Celebration, force = true)
    }

    /**
     * Triggers morning or daily first launch greeting (打招呼)
     */
    fun triggerGreeting() {
        requestTransition(DogInteractionState.Greeting)
    }

    /**
     * Puts Da Huang into sleeping state (睡覺)
     */
    fun sleep() {
        autoReturnJob?.cancel()
        autoReturnJob = null
        _currentState.value = DogInteractionState.Sleeping
        _consecutivePetCount.value = 0
    }

    /**
     * Wakes Da Huang from sleep (喚醒)
     */
    fun wakeUp() {
        if (_currentState.value is DogInteractionState.Sleeping) {
            _currentState.value = DogInteractionState.Idle
            restartIdleSleepTimer()
        }
    }

    /**
     * Immediately resets to idle
     */
    fun resetToIdle() {
        autoReturnJob?.cancel()
        autoReturnJob = null
        _currentState.value = DogInteractionState.Idle
        _consecutivePetCount.value = 0
        restartIdleSleepTimer()
    }

    /**
     * Consecutive Pet Counter Management
     */
    private fun incrementConsecutivePet() {
        _consecutivePetCount.value += 1
        consecutivePetResetJob?.cancel()
        consecutivePetResetJob = coroutineScope.launch {
            delay(COMBO_RESET_DELAY_MS)
            _consecutivePetCount.value = 0
        }
    }

    /**
     * Idle & Sleep Timer
     */
    fun restartIdleSleepTimer() {
        idleSleepJob?.cancel()
        idleSleepJob = coroutineScope.launch {
            delay(IDLE_SLEEP_THRESHOLD_MS)
            if (_currentState.value is DogInteractionState.Idle) {
                sleep()
            }
        }
    }

    /**
     * Pause timers for background
     */
    fun pauseForBackground() {
        idleSleepJob?.cancel()
        idleSleepJob = null
        autoReturnJob?.cancel()
        autoReturnJob = null
        consecutivePetResetJob?.cancel()
        consecutivePetResetJob = null
    }

    /**
     * Resume timers for foreground
     */
    fun resumeForForeground() {
        restartIdleSleepTimer()
    }

    /**
     * Full state and timer reset for unit testing
     */
    fun resetForTesting() {
        pauseForBackground()
        _currentState.value = DogInteractionState.Idle
        _consecutivePetCount.value = 0
        lastPettingType = null
        lastBodyAction = null
        onInteractionTriggered = null
    }
}
