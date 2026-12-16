//
//  FieldDogWaterApp.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import SwiftData

@main
struct FieldDogWaterApp: App {
    init() {
        Task { @MainActor in
            await RewardedAdManager.refreshStoreKitEnvironment()
            RewardedAdManager.shared.startSDK()
        }
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            WaterRecord.self,
            UserProfile.self,
            CustomDrink.self,
            UserAchievement.self,
            UserChallengeProgress.self
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(sharedModelContainer)
    }
}
