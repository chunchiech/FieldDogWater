package com.andy.fielddogwater.catalog

import com.andy.fielddogwater.domain.model.Achievement
import com.andy.fielddogwater.domain.model.AchievementMetricType

/**
 * 1:1 port of iOS Models/Achievement.swift (AchievementCatalog).
 * Contains 8 Core Pastoral Dog Achievements (all with rewardDog = true)
 * and 12 Legacy Achievements (20 total).
 */
object AchievementCatalog {

    // MARK: - Core Pastoral Dog Achievements (8 items)

    val firstGoal = Achievement(
        id = "first_goal",
        name = "飲水新手",
        englishName = "Hydration Novice",
        description = "第一次完成飲水目標",
        englishDescription = "Completed your daily hydration goal for the first time.",
        icon = "star.fill",
        metricType = AchievementMetricType.FIRST_GOAL,
        requiredValue = 1.0,
        premiumRequired = false,
        rewardDog = true
    )

    val goal7 = Achievement(
        id = "goal_7",
        name = "飲水 7 日",
        englishName = "7-Day Hydration",
        description = "累積 7 個達標日",
        englishDescription = "Accumulated 7 goal days.",
        icon = "calendar.badge.checkmark",
        metricType = AchievementMetricType.GOAL_DAYS,
        requiredValue = 7.0,
        premiumRequired = false,
        rewardDog = true
    )

    val streak3 = Achievement(
        id = "streak_3",
        name = "連續 3 天",
        englishName = "3-Day Streak",
        description = "連續 3 個日曆日達標",
        englishDescription = "Maintained a 3-day streak.",
        icon = "flame.fill",
        metricType = AchievementMetricType.STREAK_DAYS,
        requiredValue = 3.0,
        premiumRequired = false,
        rewardDog = true
    )

    val streak7 = Achievement(
        id = "streak_7",
        name = "連續 7 天",
        englishName = "7-Day Streak",
        description = "連續 7 個日曆日達標",
        englishDescription = "Maintained a 7-day streak.",
        icon = "bolt.fill",
        metricType = AchievementMetricType.STREAK_DAYS,
        requiredValue = 7.0,
        premiumRequired = false,
        rewardDog = true
    )

    val goal30 = Achievement(
        id = "goal_30",
        name = "飲水 30 日",
        englishName = "30-Day Hydration",
        description = "累積 30 個達標日",
        englishDescription = "Accumulated 30 goal days.",
        icon = "crown.fill",
        metricType = AchievementMetricType.GOAL_DAYS,
        requiredValue = 30.0,
        premiumRequired = false,
        rewardDog = true
    )

    val drinks100 = Achievement(
        id = "drinks_100",
        name = "喝水 100 次",
        englishName = "100 Drinks",
        description = "累積 100 次有效飲水紀錄",
        englishDescription = "Accumulated 100 hydration records.",
        icon = "drop.circle.fill",
        metricType = AchievementMetricType.DRINKS_COUNT,
        requiredValue = 100.0,
        premiumRequired = false,
        rewardDog = true
    )

    val collect5 = Achievement(
        id = "collect_5",
        name = "田園夥伴",
        englishName = "Field Companions",
        description = "曾經收留 5 隻不同狗狗",
        englishDescription = "Adopted 5 different field dogs.",
        icon = "pawprint.fill",
        metricType = AchievementMetricType.DOGS_COLLECTED,
        requiredValue = 5.0,
        premiumRequired = false,
        rewardDog = true
    )

    val collect10 = Achievement(
        id = "collect_10",
        name = "田園犬收藏家",
        englishName = "Field Dog Collector",
        description = "曾經收留 10 隻不同狗狗",
        englishDescription = "Adopted 10 different field dogs.",
        icon = "trophy.fill",
        metricType = AchievementMetricType.DOGS_COLLECTED,
        requiredValue = 10.0,
        premiumRequired = false,
        rewardDog = true
    )

    val pastoralAchievements: List<Achievement> = listOf(
        firstGoal,
        goal7,
        streak3,
        streak7,
        goal30,
        drinks100,
        collect5,
        collect10
    )

    // MARK: - Legacy Achievements (12 items)

    val legacyAchievements: List<Achievement> = listOf(
        Achievement(
            id = "ach_first_drink",
            name = "第一杯甘露",
            englishName = "First Sip",
            description = "完成第一次飲水打卡，開啟田野小狗陪伴之旅！",
            englishDescription = "Logged your first drink and began your field puppy journey!",
            icon = "drop.fill",
            metricType = AchievementMetricType.FIRST_DRINK,
            requiredValue = 1.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_first_goal",
            name = "第一次達標",
            englishName = "First Goal",
            description = "第一次成功達成 100% 每日飲水目標！",
            englishDescription = "Achieved 100% of your daily hydration goal for the first time!",
            icon = "star.fill",
            metricType = AchievementMetricType.FIRST_GOAL_REACHED,
            requiredValue = 1.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_streak_3",
            name = "連續 3 天",
            englishName = "3-Day Streak",
            description = "連續 3 天堅持喝水達標，好習慣正在發芽。",
            englishDescription = "Maintained a 3-day hydration streak. Good habits are sprouting!",
            icon = "flame.fill",
            metricType = AchievementMetricType.STREAK_DAYS,
            requiredValue = 3.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_streak_7",
            name = "連續 7 天",
            englishName = "7-Day Streak",
            description = "連續一整週達成目標，小狗開心地搖尾巴！",
            englishDescription = "Reached your hydration goal for a full week. Puppy is wagging its tail happily!",
            icon = "bolt.fill",
            metricType = AchievementMetricType.STREAK_DAYS,
            requiredValue = 7.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_streak_30",
            name = "連續 30 天",
            englishName = "30-Day Streak",
            description = "連續一個月不間斷，田野長成了豐碩的金黃麥浪！",
            englishDescription = "Completed a 30-day streak! Your field flourishes into golden wheat!",
            icon = "crown.fill",
            metricType = AchievementMetricType.STREAK_DAYS,
            requiredValue = 30.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_volume_10l",
            name = "喝下 10 公升",
            englishName = "10 Liters Hydration",
            description = "累計喝下超過 10,000 ml 水分。",
            englishDescription = "Reached a cumulative total of over 10,000 ml of hydration.",
            icon = "waterbottle.fill",
            metricType = AchievementMetricType.TOTAL_VOLUME_LITERS,
            requiredValue = 10.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_volume_50l",
            name = "喝下 50 公升",
            englishName = "50 Liters Hydration",
            description = "累計喝下超過 50,000 ml 水分，匯聚成涓涓細流。",
            englishDescription = "Reached a cumulative total of over 50,000 ml, flowing like a gentle stream.",
            icon = "wind",
            metricType = AchievementMetricType.TOTAL_VOLUME_LITERS,
            requiredValue = 50.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_volume_100l",
            name = "喝下 100 公升",
            englishName = "100 Liters Hydration",
            description = "累計喝下 100 公升水分，宛如滋養整片田野的大河！",
            englishDescription = "Reached 100 liters of total hydration, nourishing your entire field like a mighty river!",
            icon = "sparkles",
            metricType = AchievementMetricType.TOTAL_VOLUME_LITERS,
            requiredValue = 100.0,
            premiumRequired = true
        ),
        Achievement(
            id = "ach_first_challenge",
            name = "挑戰初勝",
            englishName = "Challenge Conquered",
            description = "成功完成第一個飲水挑戰！",
            englishDescription = "Successfully completed your first hydration challenge!",
            icon = "flag.2.crossed.fill",
            metricType = AchievementMetricType.CHALLENGES_COMPLETED,
            requiredValue = 1.0,
            premiumRequired = false
        ),
        Achievement(
            id = "ach_dogs_10",
            name = "狗狗大家庭 (10隻)",
            englishName = "Dog Pack (10)",
            description = "解鎖並結識了 10 隻不同的田園小狗！",
            englishDescription = "Unlocked and met 10 different puppy companions!",
            icon = "pawprint.fill",
            metricType = AchievementMetricType.DOGS_COLLECTED,
            requiredValue = 10.0,
            premiumRequired = true
        ),
        Achievement(
            id = "ach_dogs_30",
            name = "鄉村犬掌門 (30隻)",
            englishName = "Dog Master (30)",
            description = "收集了 30 隻個性迥異的田野好夥伴！",
            englishDescription = "Collected 30 unique field dog companions!",
            icon = "medal.fill",
            metricType = AchievementMetricType.DOGS_COLLECTED,
            requiredValue = 30.0,
            premiumRequired = true
        ),
        Achievement(
            id = "ach_custom_drink",
            name = "調飲大師",
            englishName = "Master Mixologist",
            description = "創造並記錄了自己的第一杯專屬自訂飲品！",
            englishDescription = "Created and logged your very first custom drink recipe!",
            icon = "pencil.and.outline",
            metricType = AchievementMetricType.CUSTOM_DRINKS_CREATED,
            requiredValue = 1.0,
            premiumRequired = true
        )
    )

    val allAchievements: List<Achievement> = pastoralAchievements + legacyAchievements

    fun findAchievementById(id: String?): Achievement? {
        if (id == null) return null
        return allAchievements.firstOrNull { it.id == id }
    }
}
