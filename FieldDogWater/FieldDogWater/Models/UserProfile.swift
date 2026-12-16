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
    public var unlockedDogIDs: [String] = [DogCatalog.littleWhiteDog.id]
    public var totalGoalDays: Int = 0
    public var dogUnlockProgress: Int = 0
    public var countedGoalDates: [String] = []
    public var dogUnlockDatesJSON: String = "{}"
    public var pendingEncounterDogID: String? = nil
    public var lastGoalDate: Date? = nil
    public var lastDogPenaltyDate: Date? = nil
    public var awayDogIDs: [String] = []
    public var completedAchievementIDs: [String] = []
    public var everUnlockedDogIDs: [String] = [DogCatalog.littleWhiteDog.id]
    public var rewardedAchievementDogIDs: [String] = []
    
    public init(
        id: UUID = UUID(),
        dailyGoalML: Double = 2000.0,
        dogID: String = DogCatalog.littleWhiteDog.id,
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
        retroactiveLogDates: [Date] = [],
        unlockedDogIDs: [String] = [DogCatalog.littleWhiteDog.id],
        totalGoalDays: Int = 0,
        dogUnlockProgress: Int = 0,
        countedGoalDates: [String] = [],
        dogUnlockDatesJSON: String = "{}",
        pendingEncounterDogID: String? = nil,
        lastGoalDate: Date? = nil,
        lastDogPenaltyDate: Date? = nil,
        awayDogIDs: [String] = [],
        completedAchievementIDs: [String] = [],
        everUnlockedDogIDs: [String] = [DogCatalog.littleWhiteDog.id],
        rewardedAchievementDogIDs: [String] = []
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
        self.unlockedDogIDs = unlockedDogIDs
        self.totalGoalDays = totalGoalDays
        self.dogUnlockProgress = dogUnlockProgress
        self.countedGoalDates = countedGoalDates
        self.dogUnlockDatesJSON = dogUnlockDatesJSON
        self.pendingEncounterDogID = pendingEncounterDogID
        self.lastGoalDate = lastGoalDate
        self.lastDogPenaltyDate = lastDogPenaltyDate
        self.awayDogIDs = awayDogIDs
        self.completedAchievementIDs = completedAchievementIDs
        self.everUnlockedDogIDs = everUnlockedDogIDs
        self.rewardedAchievementDogIDs = rewardedAchievementDogIDs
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
    
    // MARK: - Dog Collection Helpers
    
    public var unlockDates: [String: Date] {
        guard let data = dogUnlockDatesJSON.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: Date].self, from: data) else {
            return [:]
        }
        return dict
    }
    
    public func setUnlockDate(_ date: Date, for targetDogID: String) {
        var current = unlockDates
        current[targetDogID] = date
        if let data = try? JSONEncoder().encode(current),
           let jsonStr = String(data: data, encoding: .utf8) {
            dogUnlockDatesJSON = jsonStr
        }
    }
    
    public func ensureDefaultDogMigration() {
        // If current companion was removed or empty, fallback to littleWhiteDog (小白)
        if dogID.isEmpty || dogID == "dog_corgi" || dogID == "dog_coast_guard" || dogID == "dog_orange_chibi" {
            dogID = DogCatalog.littleWhiteDog.id
        }
        
        // Remove removed dogs from unlockedDogIDs
        unlockedDogIDs.removeAll { $0 == "dog_corgi" || $0 == "dog_coast_guard" || $0 == "dog_orange_chibi" }
        
        if unlockedDogIDs.isEmpty {
            unlockedDogIDs = [DogCatalog.littleWhiteDog.id]
        }
        // Deduplicate while preserving order
        var seen = Set<String>()
        unlockedDogIDs = unlockedDogIDs.filter { seen.insert($0).inserted }
        
        // Clean awayDogIDs
        awayDogIDs.removeAll { $0 == "dog_corgi" || $0 == "dog_coast_guard" || $0 == "dog_orange_chibi" || DogCatalog.isDogProtectedFromPenalty(dogID: $0) }
        
        // Ensure at least 1 active dog remains
        let activeDogs = unlockedDogIDs.filter { !awayDogIDs.contains($0) }
        if activeDogs.isEmpty {
            if let first = unlockedDogIDs.first {
                awayDogIDs.removeAll { $0 == first }
            } else {
                unlockedDogIDs = [DogCatalog.littleWhiteDog.id]
            }
        }
        
        // Clean everUnlockedDogIDs
        everUnlockedDogIDs.removeAll { $0 == "dog_corgi" || $0 == "dog_coast_guard" || $0 == "dog_orange_chibi" }
        if everUnlockedDogIDs.isEmpty {
            everUnlockedDogIDs = Array(Set(unlockedDogIDs))
        }
        for dog in unlockedDogIDs {
            if !everUnlockedDogIDs.contains(dog) {
                everUnlockedDogIDs.append(dog)
            }
        }
        
        // Clean rewardedAchievementDogIDs
        rewardedAchievementDogIDs.removeAll { $0 == "dog_corgi" || $0 == "dog_coast_guard" || $0 == "dog_orange_chibi" }
        
        // Clean pendingEncounterDogID
        if let pending = pendingEncounterDogID, pending == "dog_corgi" || pending == "dog_coast_guard" || pending == "dog_orange_chibi" {
            pendingEncounterDogID = nil
        }
    }
}
