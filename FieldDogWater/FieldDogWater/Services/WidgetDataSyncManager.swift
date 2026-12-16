//
//  WidgetDataSyncManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import SwiftUI
#if canImport(WidgetKit)
import WidgetKit
#endif

public struct WidgetHydrationData: Codable, Equatable {
    public var todayIntakeML: Double
    public var dailyGoalML: Double
    public var remainingML: Double
    public var progress: Double
    public var dogID: String
    public var dogName: String
    public var isGoalReached: Bool
    public var lastUpdated: Date
    
    public init(
        todayIntakeML: Double = 0.0,
        dailyGoalML: Double = 2000.0,
        dogID: String = DogCatalog.littleWhiteDog.id,
        dogName: String = "小白 (雲朵)",
        lastUpdated: Date = Date()
    ) {
        self.todayIntakeML = todayIntakeML
        self.dailyGoalML = dailyGoalML
        self.remainingML = max(0.0, dailyGoalML - todayIntakeML)
        self.progress = dailyGoalML > 0 ? min(1.0, todayIntakeML / dailyGoalML) : 0.0
        self.dogID = dogID
        self.dogName = dogName
        self.isGoalReached = todayIntakeML >= dailyGoalML
        self.lastUpdated = lastUpdated
    }
}

public final class WidgetDataSyncManager {
    public static let shared = WidgetDataSyncManager()
    
    public static let appGroupSuiteName = "group.com.andy.myai.FieldDogWater"
    private static let storageKey = "fielddogwater_widget_hydration_data"
    
    private var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: Self.appGroupSuiteName) ?? UserDefaults.standard
    }
    
    private init() {}
    
    public func syncTodayHydration(
        todayIntakeML: Double,
        dailyGoalML: Double,
        dogID: String,
        dogName: String
    ) {
        let data = WidgetHydrationData(
            todayIntakeML: todayIntakeML,
            dailyGoalML: dailyGoalML,
            dogID: dogID,
            dogName: dogName,
            lastUpdated: Date()
        )
        
        save(data: data)
        
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }
    
    public func save(data: WidgetHydrationData) {
        if let encoded = try? JSONEncoder().encode(data) {
            // Write to shared App Group container
            sharedDefaults?.set(encoded, forKey: Self.storageKey)
            // Also write to standard UserDefaults as robust backup
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }
    
    public func fetchCurrentWidgetData() -> WidgetHydrationData {
        if let data = sharedDefaults?.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(WidgetHydrationData.self, from: data) {
            return decoded
        }
        
        if let fallbackData = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(WidgetHydrationData.self, from: fallbackData) {
            return decoded
        }
        
        return WidgetHydrationData()
    }
}
