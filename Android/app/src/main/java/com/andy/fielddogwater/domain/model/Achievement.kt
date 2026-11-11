package com.andy.fielddogwater.domain.model

enum class AchievementMetricType {
    FIRST_GOAL,
    GOAL_DAYS,
    STREAK_DAYS,
    DRINKS_COUNT,
    DOGS_COLLECTED,
    FIRST_DRINK,
    FIRST_GOAL_REACHED,
    TOTAL_VOLUME_LITERS,
    CHALLENGES_COMPLETED,
    FIELDS_UNLOCKED,
    CUSTOM_DRINKS_CREATED
}

data class Achievement(
    val id: String,
    val name: String,
    val englishName: String,
    val description: String,
    val englishDescription: String = "",
    val icon: String,
    val metricType: AchievementMetricType,
    val requiredValue: Double,
    val premiumRequired: Boolean = false,
    val rewardDog: Boolean = false
) {
    fun getDisplayName(isEnglish: Boolean = false): String {
        return if (isEnglish && englishName.isNotBlank()) englishName else name
    }

    fun getDisplayDescription(isEnglish: Boolean = false): String {
        return if (isEnglish && englishDescription.isNotBlank()) englishDescription else description
    }
}
