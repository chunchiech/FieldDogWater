//
//  UserProfile.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import SwiftData

@Model
public final class UserProfile {
    public var id: UUID
    public var dailyGoalML: Double
    public var dogID: String
    public var fieldID: String
    public var currentStreak: Int
    public var longestStreak: Int
    public var lastHydrationDate: Date?
    public var notificationsEnabled: Bool
    public var healthKitEnabled: Bool
    public var onboardingCompleted: Bool
    public var createdAt: Date
    public var weightKg: Double?
    public var activityLevel: String?
    
    public init(
        id: UUID = UUID(),
        dailyGoalML: Double = 2000.0,
        dogID: String = "dog_yellow",
        fieldID: String = "field_morning_paddy",
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastHydrationDate: Date? = nil,
        notificationsEnabled: Bool = true,
        healthKitEnabled: Bool = false,
        onboardingCompleted: Bool = true,
        createdAt: Date = Date(),
        weightKg: Double? = 60.0,
        activityLevel: String? = "moderate"
    ) {
        self.id = id
        self.dailyGoalML = dailyGoalML
        self.dogID = dogID
        self.fieldID = fieldID
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastHydrationDate = lastHydrationDate
        self.notificationsEnabled = notificationsEnabled
        self.healthKitEnabled = healthKitEnabled
        self.onboardingCompleted = onboardingCompleted
        self.createdAt = createdAt
        self.weightKg = weightKg
        self.activityLevel = activityLevel
    }
}
