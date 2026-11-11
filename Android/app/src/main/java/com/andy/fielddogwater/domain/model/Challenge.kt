package com.andy.fielddogwater.domain.model

data class Challenge(
    val id: String,
    val name: String,
    val englishName: String,
    val description: String,
    val englishDescription: String = "",
    val durationDays: Int,
    val icon: String = "flag.checkered",
    val colorHex: String = "3498DB",
    val rewardBadge: String,
    val englishRewardBadge: String = "",
    val rewardDogId: String? = null,
    val premiumRequired: Boolean = false
) {
    fun getDisplayName(isEnglish: Boolean = false): String {
        return if (isEnglish && englishName.isNotBlank()) englishName else name
    }

    fun getDisplayDescription(isEnglish: Boolean = false): String {
        return if (isEnglish && englishDescription.isNotBlank()) englishDescription else description
    }

    fun getDisplayRewardBadge(isEnglish: Boolean = false): String {
        return if (isEnglish && englishRewardBadge.isNotBlank()) englishRewardBadge else rewardBadge
    }
}
