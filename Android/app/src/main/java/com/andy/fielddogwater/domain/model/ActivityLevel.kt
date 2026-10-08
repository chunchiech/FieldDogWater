package com.andy.fielddogwater.domain.model

enum class ActivityLevel(
    val id: String,
    val factorMlPerKg: Double,
    val title: String,
    val description: String,
    val englishTitle: String,
    val englishDescription: String
) {
    SEDENTARY(
        "sedentary", 30.0,
        "輕度活動 (久坐)", "以坐姿為主，少有劇烈運動",
        "Sedentary", "Mostly sitting, with light movement"
    ),
    MODERATE(
        "moderate", 35.0,
        "中度活動 (常走動)", "經常步行、偶爾輕度運動",
        "Moderately Active", "Frequently walking, occasional exercise"
    ),
    VERY_ACTIVE(
        "veryActive", 40.0,
        "高度活動 (常運動)", "規律運動、健身或重度體力勞動",
        "Highly Active", "Regular workouts, running, or outdoor work"
    );

    companion object {
        fun fromId(id: String): ActivityLevel {
            return entries.find { it.id.equals(id, ignoreCase = true) } ?: MODERATE
        }
    }
}
