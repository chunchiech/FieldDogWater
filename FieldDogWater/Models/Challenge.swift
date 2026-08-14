//
//  Challenge.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct Challenge: Identifiable, Hashable, Codable {
    public let id: String
    public let name: String
    public let englishName: String
    public let description: String
    public let durationDays: Int
    public let icon: String
    public let colorHex: String
    public let rewardBadge: String
    public let rewardDogID: String?
    public let premiumRequired: Bool
    
    public init(
        id: String,
        name: String,
        englishName: String,
        description: String,
        durationDays: Int,
        icon: String = "flag.checkered",
        colorHex: String = "3498DB",
        rewardBadge: String,
        rewardDogID: String? = nil,
        premiumRequired: Bool = false
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.description = description
        self.durationDays = durationDays
        self.icon = icon
        self.colorHex = colorHex
        self.rewardBadge = rewardBadge
        self.rewardDogID = rewardDogID
        self.premiumRequired = premiumRequired
    }
    
    public var displayName: String {
        let key = "chal_name_\(id)"
        let fallback = Locale.current.language.languageCode?.identifier == "en" ? englishName : name
        return NSLocalizedString(key, value: fallback, comment: "")
    }
    
    public var displayDescription: String {
        let key = "chal_desc_\(id)"
        return NSLocalizedString(key, value: description, comment: "")
    }
}

public struct ChallengeCatalog {
    public static let allChallenges: [Challenge] = [
        Challenge(
            id: "chal_7_days",
            name: "7 天飲水初體驗",
            englishName: "7-Day Hydration Sprint",
            description: "連續 7 天達成每日水分目標，養成良好飲水習慣。",
            durationDays: 7,
            icon: "flame.fill",
            colorHex: "FF7043",
            rewardBadge: "🌱 飲水新手徽章",
            rewardDogID: "dog_paddy_guardian",
            premiumRequired: false
        ),
        Challenge(
            id: "chal_14_days",
            name: "14 天田野進階",
            englishName: "14-Day Habit Builder",
            description: "連續 14 天持續達標，讓身體代謝煥然一新。",
            durationDays: 14,
            icon: "sparkles",
            colorHex: "42A5F5",
            rewardBadge: "🌿 綠意初顯徽章",
            rewardDogID: "dog_creek_runner",
            premiumRequired: true
        ),
        Challenge(
            id: "chal_30_days",
            name: "30 天田野大冒險",
            englishName: "30-Day Master Challenge",
            description: "整整一個月堅持達標，收穫金黃豐收的壯麗田野！",
            durationDays: 30,
            icon: "crown.fill",
            colorHex: "FFA000",
            rewardBadge: "🌾 豐收大師徽章",
            rewardDogID: "dog_golden_luck",
            premiumRequired: true
        ),
        Challenge(
            id: "chal_no_sugar",
            name: "7 天無糖純淨生活",
            englishName: "7 Days Zero Sugar",
            description: "連續 7 天只喝白開水、無糖茶或黑咖啡，告別含糖飲料。",
            durationDays: 7,
            icon: "heart.fill",
            colorHex: "66BB6A",
            rewardBadge: "💧 純淨生活徽章",
            rewardDogID: "dog_mountain_scout",
            premiumRequired: true
        ),
        Challenge(
            id: "chal_low_caffeine",
            name: "7 天低咖啡因舒緩",
            englishName: "Low Caffeine Week",
            description: "減少過量咖啡因攝取，以溫水與花草茶滋養身心。",
            durationDays: 7,
            icon: "cup.and.saucer.fill",
            colorHex: "8D6E63",
            rewardBadge: "☕️ 平和舒緩徽章",
            rewardDogID: "dog_tea_harvester",
            premiumRequired: true
        ),
        Challenge(
            id: "chal_morning_water",
            name: "晨起第一杯溫水",
            englishName: "Morning Warm Water",
            description: "連續 7 天在早上 9 點前喝下一杯 300ml 溫水喚醒腸胃。",
            durationDays: 7,
            icon: "sun.max.fill",
            colorHex: "FFA726",
            rewardBadge: "☀️ 晨曦早鳥徽章",
            rewardDogID: "dog_morning_bark",
            premiumRequired: false
        ),
        Challenge(
            id: "chal_consistent",
            name: "勻速規律補水",
            englishName: "Consistent Hydration",
            description: "連續 7 天每天至少分 4 個不同時段記錄飲水，告別一次暴飲。",
            durationDays: 7,
            icon: "clock.badge.checkmark.fill",
            colorHex: "26A69A",
            rewardBadge: "⏰ 規律節奏徽章",
            rewardDogID: "dog_farmhouse_bao",
            premiumRequired: true
        ),
        Challenge(
            id: "chal_weekend",
            name: "週末不偷懶飲水",
            englishName: "Weekend Hydration",
            description: "在週末依然維持充足補水，不因放假而忘記健康。",
            durationDays: 7,
            icon: "figure.walk",
            colorHex: "AB47BC",
            rewardBadge: "🎈 週末活力徽章",
            rewardDogID: "dog_dou_dou",
            premiumRequired: false
        ),
        Challenge(
            id: "chal_healthy_drinks",
            name: "健康果蔬與無糖茶",
            englishName: "Healthy Drinks Challenge",
            description: "為期 10 天多嘗試新鮮果蔬汁與傳統草本茶飲。",
            durationDays: 10,
            icon: "wineglass.fill",
            colorHex: "26C6DA",
            rewardBadge: "🍹 繽紛營養徽章",
            rewardDogID: "dog_orchard_scent",
            premiumRequired: true
        ),
        Challenge(
            id: "chal_hydration_master",
            name: "喝水大宗師 30 天",
            englishName: "Grandmaster Hydration",
            description: "連續 30 天達成每日目標 120% 以上，登峰造極！",
            durationDays: 30,
            icon: "trophy.fill",
            colorHex: "E91E63",
            rewardBadge: "🏆 傳奇宗師徽章",
            rewardDogID: "dog_ink_master",
            premiumRequired: true
        )
    ]
    
    public static func challenge(for id: String) -> Challenge? {
        allChallenges.first(where: { $0.id == id })
    }
}
