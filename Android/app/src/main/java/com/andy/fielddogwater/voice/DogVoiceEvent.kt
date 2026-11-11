package com.andy.fielddogwater.voice

/**
 * Voice interaction scenarios for FieldDogWater rural dog companion.
 */
enum class DogVoiceEvent {
    /** User taps the companion dog on the home screen */
    DOG_TAP,

    /** Successfully logged a water record */
    WATER_RECORDED,

    /** Completed the daily water goal */
    WATER_GOAL_COMPLETED,

    /** Unlocked / adopted a new dog companion */
    DOG_UNLOCKED,

    /** In-app hydration reminder popup / banner */
    WATER_REMINDER,

    /** Quick water add button successfully pressed */
    QUICK_ADD_SUCCESS,

    /** Idle or gentle encouragement */
    ENCOURAGEMENT
}
