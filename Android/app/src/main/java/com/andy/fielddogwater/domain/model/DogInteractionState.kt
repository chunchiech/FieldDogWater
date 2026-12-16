package com.andy.fielddogwater.domain.model

/**
 * Specific cute action types matching iOS CuteActionType.
 */
enum class CuteActionType(val rawValue: String) {
    BOUNCE("bounce"),
    PLAYFUL_WIGGLE("playfulWiggle"),
    GENTLE_STRETCH("gentleStretch")
}

/**
 * Specific playing action type matching iOS PlayActionType.
 */
enum class PlayActionType(val rawValue: String) {
    BOUNCE("bounce"),
    PLAYFUL_WIGGLE("playfulWiggle"),
    GENTLE_STRETCH("gentleStretch")
}

/**
 * Specific petting types matching iOS PettingType.
 */
sealed class PettingType {
    object Head : PettingType()
    object Ears : PettingType()
    data class Body(val action: CuteActionType) : PettingType()
    object Belly : PettingType()
    object BellyRoll : PettingType()
    object Continuous : PettingType()
    object Nuzzle : PettingType()
}

/**
 * Legacy puppet state matching iOS DogPuppetState for backward compatibility.
 */
enum class DogPuppetState {
    NORMAL,
    SPOILED_NUZZLE,
    CUTE_ACTION,
    HAPPY_JUMP,
    CELEBRATE_GOAL,
    IDLE_REST,
    REMINDER_PROMPT;

    val toInteractionState: DogInteractionState
        get() = when (this) {
            NORMAL -> DogInteractionState.Idle
            SPOILED_NUZZLE -> DogInteractionState.Petting(PettingType.Head)
            CUTE_ACTION -> DogInteractionState.Petting(PettingType.Body(CuteActionType.BOUNCE))
            HAPPY_JUMP -> DogInteractionState.Drinking
            CELEBRATE_GOAL -> DogInteractionState.Celebration
            IDLE_REST -> DogInteractionState.Sleeping
            REMINDER_PROMPT -> DogInteractionState.Greeting
        }
}

/**
 * Unified virtual companion interaction state machine for Da Huang (大黃) and companions.
 * Directly aligns with iOS `DogInteractionState.swift`.
 */
sealed class DogInteractionState {
    abstract val priority: Int

    object Idle : DogInteractionState() {
        override val priority: Int = 0
    }

    object Sleeping : DogInteractionState() {
        override val priority: Int = 20
    }

    object Happy : DogInteractionState() {
        override val priority: Int = 30
    }

    object Speaking : DogInteractionState() {
        override val priority: Int = 40
    }

    data class Playing(val action: PlayActionType) : DogInteractionState() {
        override val priority: Int = 45
    }

    data class Petting(val type: PettingType) : DogInteractionState() {
        override val priority: Int
            get() = when (type) {
                is PettingType.BellyRoll -> 65
                is PettingType.Continuous -> 60
                else -> 50
            }
    }

    object Greeting : DogInteractionState() {
        override val priority: Int = 75
    }

    object Drinking : DogInteractionState() {
        override val priority: Int = 90
    }

    object Celebration : DogInteractionState() {
        override val priority: Int = 100
    }

    /**
     * Whether this state can transition to [nextState] respecting priority hierarchy.
     */
    fun canTransition(nextState: DogInteractionState): Boolean {
        if (this == nextState) return true
        if (nextState is Idle) return true
        if (this.priority >= 90 && nextState.priority < this.priority) return false
        if (this is Sleeping) return true
        return nextState.priority >= this.priority
    }

    /**
     * Recommended animation duration in milliseconds before auto-returning to Idle.
     * Returns null for standing states (Idle, Sleeping).
     */
    val autoReturnDurationMillis: Long?
        get() = when (this) {
            is Idle, is Sleeping -> null
            is Celebration -> 2500L
            is Drinking -> 1400L
            is Greeting -> 2000L
            is Petting -> when (type) {
                is PettingType.Head -> 1800L
                is PettingType.Ears -> 1500L
                is PettingType.Body -> 1200L
                is PettingType.Belly -> 1600L
                is PettingType.BellyRoll -> 2200L
                is PettingType.Continuous -> 2400L
                is PettingType.Nuzzle -> 1800L
            }
            is Playing -> 1300L
            is Speaking -> 2000L
            is Happy -> 1500L
        }

    /**
     * Converts to legacy [DogPuppetState].
     */
    val legacyPuppetState: DogPuppetState
        get() = when (this) {
            is Idle -> DogPuppetState.NORMAL
            is Greeting -> DogPuppetState.REMINDER_PROMPT
            is Petting -> when (type) {
                is PettingType.Body -> DogPuppetState.CUTE_ACTION
                else -> DogPuppetState.SPOILED_NUZZLE
            }
            is Playing -> DogPuppetState.CUTE_ACTION
            is Speaking, is Happy -> DogPuppetState.NORMAL
            is Sleeping -> DogPuppetState.IDLE_REST
            is Drinking -> DogPuppetState.HAPPY_JUMP
            is Celebration -> DogPuppetState.CELEBRATE_GOAL
        }
}
