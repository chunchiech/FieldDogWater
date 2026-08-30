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
    public var onboardingCompleted: Bool
    public var createdAt: Date
    public var weightKg: Double?
    public var weightUnitRaw: String = "kg"
    public var biologicalSexRaw: String? = nil
    public var activityLevel: String?
    public var volumeUnitRaw: String = "ml"
    public var retroactiveLogDates: [Date] = []
    
    public init(
        id: UUID = UUID(),
        dailyGoalML: Double = 2000.0,
        dogID: String = "dog_yellow",
        fieldID: String = "field_morning_paddy",
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastHydrationDate: Date? = nil,
        notificationsEnabled: Bool = true,
        onboardingCompleted: Bool = false,
        createdAt: Date = Date(),
        weightKg: Double? = 60.0,
        weightUnitRaw: String = "kg",
        biologicalSexRaw: String? = nil,
        activityLevel: String? = "moderate",
        volumeUnitRaw: String = "ml",
        retroactiveLogDates: [Date] = []
    ) {
        self.id = id
        self.dailyGoalML = dailyGoalML
        self.dogID = dogID
        self.fieldID = fieldID
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastHydrationDate = lastHydrationDate
        self.notificationsEnabled = notificationsEnabled
        self.onboardingCompleted = onboardingCompleted
        self.createdAt = createdAt
        self.weightKg = weightKg
        self.weightUnitRaw = weightUnitRaw
        self.biologicalSexRaw = biologicalSexRaw
        self.activityLevel = activityLevel
        self.volumeUnitRaw = volumeUnitRaw
        self.retroactiveLogDates = retroactiveLogDates
    }
    
    // MARK: - Typed Enums
    
    public var volumeUnit: VolumeUnit {
        get { VolumeUnit(rawValue: volumeUnitRaw) ?? .ml }
        set { volumeUnitRaw = newValue.rawValue }
    }
    
    public var weightUnit: WeightUnit {
        get { WeightUnit(rawValue: weightUnitRaw) ?? .kg }
        set { weightUnitRaw = newValue.rawValue }
    }
    
    public var biologicalSex: BiologicalSex {
        get {
            guard let raw = biologicalSexRaw else { return .unspecified }
            return BiologicalSex(rawValue: raw) ?? .unspecified
        }
        set { biologicalSexRaw = newValue.rawValue }
    }
    
    public var activityLevelEnum: ActivityLevel {
        get {
            guard let raw = activityLevel else { return .moderate }
            return ActivityLevel(rawValue: raw) ?? .moderate
        }
        set { activityLevel = newValue.rawValue }
    }
    
    /// Returns the number of retroactive logs performed in the given month
    public func retroactiveLogsCount(for month: Date = Date(), calendar: Calendar = .current) -> Int {
        return retroactiveLogDates.filter { date in
            calendar.isDate(date, equalTo: month, toGranularity: .month)
        }.count
    }
}
