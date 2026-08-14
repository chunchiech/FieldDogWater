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
    public let icon: String
    public let metricType: AchievementMetricType
    public let requiredValue: Double
    public let premiumRequired: Bool
    
    public init(
        id: String,
        name: String,
        englishName: String,
        description: String,
        icon: String,
        metricType: AchievementMetricType,
        requiredValue: Double,
        premiumRequired: Bool = false
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.description = description
        self.icon = icon
        self.metricType = metricType
        self.requiredValue = requiredValue
        self.premiumRequired = premiumRequired
    }
    
    public var displayName: String {
        let key = "ach_name_\(id)"
        let fallback = Locale.current.language.languageCode?.identifier == "en" ? englishName : name
        return NSLocalizedString(key, value: fallback, comment: "")
    }
    
    public var displayDescription: String {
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
            icon: "pencil.and.outline",
            metricType: .customDrinksCreated,
            requiredValue: 1,
            premiumRequired: true
        )
    ]
}
