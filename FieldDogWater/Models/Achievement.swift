//
//  Achievement.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum AchievementMetricType: String, Codable {
    case firstDrink
    case firstGoalReached
    case streakDays
    case totalVolumeLiters
    case challengesCompleted
    case dogsCollected
    case fieldsUnlocked
    case customDrinksCreated
}

public struct Achievement: Identifiable, Hashable, Codable {
    public let id: String
    public let name: String
    public let englishName: String
    public let description: String
    public let englishDescription: String
    public let icon: String
    public let metricType: AchievementMetricType
    public let requiredValue: Double
    public let premiumRequired: Bool
    
    public init(
        id: String,
        name: String,
        englishName: String,
        description: String,
        englishDescription: String = "",
        icon: String,
        metricType: AchievementMetricType,
        requiredValue: Double,
        premiumRequired: Bool = false
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.description = description
        self.englishDescription = englishDescription
        self.icon = icon
        self.metricType = metricType
        self.requiredValue = requiredValue
        self.premiumRequired = premiumRequired
    }
    
    public var displayName: String {
        if LocaleHelper.isEnglish {
            return englishName.isEmpty ? name : englishName
        }
        let key = "ach_name_\(id)"
        return NSLocalizedString(key, value: name, comment: "")
    }
    
    public var displayDescription: String {
        if LocaleHelper.isEnglish {
            return englishDescription.isEmpty ? description : englishDescription
        }
        let key = "ach_desc_\(id)"
        return NSLocalizedString(key, value: description, comment: "")
    }
}

public struct AchievementCatalog {
    public static let allAchievements: [Achievement] = [
        Achievement(
            id: "ach_first_drink",
            name: "第一杯甘露",
            englishName: "First Sip",
            description: "完成第一次飲水打卡，開啟田野小狗陪伴之旅！",
            englishDescription: "Logged your first drink and began your field puppy journey!",
            icon: "drop.fill",
            metricType: .firstDrink,
            requiredValue: 1,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_first_goal",
            name: "第一次達標",
            englishName: "First Goal",
            description: "第一次成功達成 100% 每日飲水目標！",
            englishDescription: "Achieved 100% of your daily hydration goal for the first time!",
            icon: "star.fill",
            metricType: .firstGoalReached,
            requiredValue: 1,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_streak_3",
            name: "連續 3 天",
            englishName: "3-Day Streak",
            description: "連續 3 天堅持喝水達標，好習慣正在發芽。",
            englishDescription: "Maintained a 3-day hydration streak. Good habits are sprouting!",
            icon: "flame.fill",
            metricType: .streakDays,
            requiredValue: 3,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_streak_7",
            name: "連續 7 天",
            englishName: "7-Day Streak",
            description: "連續一整週達成目標，小狗開心地搖尾巴！",
            englishDescription: "Reached your hydration goal for a full week. Puppy is wagging its tail happily!",
            icon: "bolt.fill",
            metricType: .streakDays,
            requiredValue: 7,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_streak_30",
            name: "連續 30 天",
            englishName: "30-Day Streak",
            description: "連續一個月不間斷，田野長成了豐碩的金黃麥浪！",
            englishDescription: "Completed a 30-day streak! Your field flourishes into golden wheat!",
            icon: "crown.fill",
            metricType: .streakDays,
            requiredValue: 30,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_volume_10l",
            name: "喝下 10 公升",
            englishName: "10 Liters Hydration",
            description: "累計喝下超過 10,000 ml 水分。",
            englishDescription: "Reached a cumulative total of over 10,000 ml of hydration.",
            icon: "waterbottle.fill",
            metricType: .totalVolumeLiters,
            requiredValue: 10.0,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_volume_50l",
            name: "喝下 50 公升",
            englishName: "50 Liters Hydration",
            description: "累計喝下超過 50,000 ml 水分，匯聚成涓涓細流。",
            englishDescription: "Reached a cumulative total of over 50,000 ml, flowing like a gentle stream.",
            icon: "wind",
            metricType: .totalVolumeLiters,
            requiredValue: 50.0,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_volume_100l",
            name: "喝下 100 公升",
            englishName: "100 Liters Hydration",
            description: "累計喝下 100 公升水分，宛如滋養整片田野的大河！",
            englishDescription: "Reached 100 liters of total hydration, nourishing your entire field like a mighty river!",
            icon: "sparkles",
            metricType: .totalVolumeLiters,
            requiredValue: 100.0,
            premiumRequired: true
        ),
        Achievement(
            id: "ach_first_challenge",
            name: "挑戰初勝",
            englishName: "Challenge Conquered",
            description: "成功完成第一個飲水挑戰！",
            englishDescription: "Successfully completed your first hydration challenge!",
            icon: "flag.2.crossed.fill",
            metricType: .challengesCompleted,
            requiredValue: 1,
            premiumRequired: false
        ),
        Achievement(
            id: "ach_dogs_10",
            name: "狗狗大家庭 (10隻)",
            englishName: "Dog Pack (10)",
            description: "解鎖並結識了 10 隻不同的田園小狗！",
            englishDescription: "Unlocked and met 10 different puppy companions!",
            icon: "pawprint.fill",
            metricType: .dogsCollected,
            requiredValue: 10,
            premiumRequired: true
        ),
        Achievement(
            id: "ach_dogs_30",
            name: "鄉村犬掌門 (30隻)",
            englishName: "Dog Master (30)",
            description: "收集了 30 隻個性迥異的田野好夥伴！",
            englishDescription: "Collected 30 unique field dog companions!",
            icon: "medal.fill",
            metricType: .dogsCollected,
            requiredValue: 30,
            premiumRequired: true
        ),
        Achievement(
            id: "ach_custom_drink",
            name: "調飲大師",
            englishName: "Master Mixologist",
            description: "創造並記錄了自己的第一杯專屬自訂飲品！",
            englishDescription: "Created and logged your very first custom drink recipe!",
            icon: "pencil.and.outline",
            metricType: .customDrinksCreated,
            requiredValue: 1,
            premiumRequired: true
        )
    ]
}
