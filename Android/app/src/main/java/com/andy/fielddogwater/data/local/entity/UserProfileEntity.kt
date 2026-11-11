package com.andy.fielddogwater.data.local.entity

import androidx.room.Entity
import androidx.room.PrimaryKey

@Entity(tableName = "user_profiles")
data class UserProfileEntity(
    @PrimaryKey
    val id: String = DEFAULT_PROFILE_ID,
    val dailyGoalMl: Double = 2000.0,
    val weightKg: Double = 60.0,
    val activityLevel: String = "moderate",
    val onboardingCompleted: Boolean = false,
    val selectedDogId: String = "dog_white",
    val lastCountedGoalDate: String? = null,
    val pendingEncounterDogId: String? = null,
    val lastDogPenaltyDate: String? = null,
    val penaltyWindowsApplied: Int = 0,
    val createdAt: Long = System.currentTimeMillis(),
    val selectedFieldId: String = "field_morning_paddy",
    val currentStreak: Int = 0,
    val longestStreak: Int = 0,
    val lastHydrationDate: Long? = null,
    val notificationsEnabled: Boolean = true,
    val volumeUnit: String = "ml",
    val weightUnit: String = "kg",
    val biologicalSex: String? = null,
    val totalGoalDays: Int = 0,
    val dogUnlockProgress: Int = 0,
    val countedGoalDatesJson: String = "[]",
    val retroactiveDatesJson: String = "[]"
) {
    companion object {
        const val DEFAULT_PROFILE_ID = "default_user_profile"
    }
}
