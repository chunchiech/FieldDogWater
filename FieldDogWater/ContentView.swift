//
//  ContentView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        MainTabView()
    }
}

// MARK: - Previews

#Preview("Main Tab View") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self, configurations: config)
    
    let profile = UserProfile(dailyGoalML: 2000, onboardingCompleted: true)
    container.mainContext.insert(profile)
    container.mainContext.insert(WaterRecord(amountML: 350, drinkTypeID: "water"))
    container.mainContext.insert(WaterRecord(amountML: 500, drinkTypeID: "tea"))
    
    return MainTabView()
        .modelContainer(container)
}

#Preview("Home View") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self, configurations: config)
    let vm = HydrationViewModel(modelContext: container.mainContext)
    
    return HomeView(viewModel: vm)
        .modelContainer(container)
}

#Preview("Field View") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self, configurations: config)
    let vm = HydrationViewModel(modelContext: container.mainContext)
    
    return FieldView(viewModel: vm)
        .modelContainer(container)
}

#Preview("Dog Gallery View") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self, configurations: config)
    let vm = HydrationViewModel(modelContext: container.mainContext)
    
    return DogGalleryView(viewModel: vm)
        .modelContainer(container)
}

#Preview("Statistics View") {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self, configurations: config)
    let vm = HydrationViewModel(modelContext: container.mainContext)
    
    return StatisticsView(viewModel: vm)
        .modelContainer(container)
}

#Preview("Premium Paywall View") {
    PremiumPaywallView()
}
