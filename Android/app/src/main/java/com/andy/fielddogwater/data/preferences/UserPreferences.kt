package com.andy.fielddogwater.data.preferences

import android.content.Context
import android.content.SharedPreferences

class UserPreferences(context: Context) {
    private val prefs: SharedPreferences =
        context.getSharedPreferences("field_dog_water_prefs", Context.MODE_PRIVATE)

    var dailyGoalMl: Int
        get() = prefs.getInt(KEY_DAILY_GOAL, 2000)
        set(value) = prefs.edit().putInt(KEY_DAILY_GOAL, value).apply()

    var selectedDogId: String
        get() = prefs.getString(KEY_SELECTED_DOG, "dog_yellow") ?: "dog_yellow"
        set(value) = prefs.edit().putString(KEY_SELECTED_DOG, value).apply()

    companion object {
        private const val KEY_DAILY_GOAL = "daily_goal_ml"
        private const val KEY_SELECTED_DOG = "selected_dog_id"
    }
}
