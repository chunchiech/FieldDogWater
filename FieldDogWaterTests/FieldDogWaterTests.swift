//
//  FieldDogWaterTests.swift
//  FieldDogWaterTests
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Testing
import XCTest
import Foundation
import SwiftData
import StoreKit
import StoreKitTest
@testable import FieldDogWater

@MainActor
struct FieldDogWaterTests {

    // MARK: - 1. Hydration & Coefficient Tests
    
    @Test func testHydrationCoefficients() async throws {
        let water = DrinkCatalog.defaultWater
        #expect(water.hydrationCoefficient == 1.0)
        
        let coffee = DrinkCatalog.blackCoffee
        #expect(coffee.hydrationCoefficient == 0.85)
        
        let tea = DrinkCatalog.greenTea
        #expect(tea.hydrationCoefficient == 0.95)
        
        // 500ml Coffee effective intake = 425ml
        let effectiveCoffee = 500.0 * coffee.hydrationCoefficient
        #expect(effectiveCoffee == 425.0)
    }
    
    // MARK: - 2. Daily Hydration Total & Progress Tests
    
    @Test func testDailyHydrationTotalAndProgress() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        // Add 250ml water (coefficient 1.0)
        vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        
        // Add 500ml tea (coefficient 0.95 -> 475ml)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.greenTea)
        
        let totalIntake = vm.todayTotalIntakeML
        let effectiveHydration = vm.todayEffectiveHydrationML
        let progress = vm.progress
        
        #expect(totalIntake == 750.0)
        #expect(effectiveHydration == 725.0) // 250 + 475
        #expect(abs(progress - (725.0 / 2000.0)) < 0.001)
    }
    
    // MARK: - 3. Main Hydration Interactions (+250, +350, +500, Custom)
    
    @Test func testMainHydrationInteractions() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        // 1. +250 ml
        vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        #expect(vm.todayTotalIntakeML == 250.0)
        #expect(vm.progress == 0.125)
        #expect(vm.currentDogMood == .veryThirsty)
        #expect(vm.currentFieldStage == .wasteland)
        
        // 2. +350 ml (Total: 600 ml -> 30%)
        vm.addWater(amountML: 350, drinkType: DrinkCatalog.defaultWater)
        #expect(vm.todayTotalIntakeML == 600.0)
        #expect(vm.progress == 0.30)
        #expect(vm.currentDogMood == .wakingUp)
        #expect(vm.currentFieldStage == .tinySprouts)
        
        // 3. +500 ml (Total: 1100 ml -> 55%)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater)
        #expect(vm.todayTotalIntakeML == 1100.0)
        #expect(vm.progress == 0.55)
        #expect(vm.currentDogMood == .energizing)
        #expect(vm.currentFieldStage == .growingPlants)
        
        // 4. Custom amount +400 ml (Total: 1500 ml -> 75%)
        vm.addWater(amountML: 400, drinkType: DrinkCatalog.defaultWater)
        #expect(vm.todayTotalIntakeML == 1500.0)
        #expect(vm.progress == 0.75)
        #expect(vm.currentDogMood == .cheerful)
        #expect(vm.currentFieldStage == .ricePaddy)
        
        // 5. Custom amount +300 ml (Total: 1800 ml -> 90%)
        vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater)
        #expect(vm.todayTotalIntakeML == 1800.0)
        #expect(vm.progress == 0.90)
        #expect(vm.currentDogMood == .excited)
        #expect(vm.currentFieldStage == .nearComplete)
        
        // 6. Custom amount +250 ml (Total: 2050 ml -> 102.5%)
        vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        #expect(vm.todayTotalIntakeML == 2050.0)
        #expect(vm.progress >= 1.0)
        #expect(vm.currentDogMood == .fullyHydrated)
        #expect(vm.currentFieldStage == .lushParadise)
    }
    
    // MARK: - 4. Goal Completion & Mood Progression Tests
    
    @Test func testGoalCompletionAndDogMood() async throws {
        #expect(DogMood.from(progress: 0.10) == .veryThirsty)
        #expect(DogMood.from(progress: 0.30) == .wakingUp)
        #expect(DogMood.from(progress: 0.50) == .energizing)
        #expect(DogMood.from(progress: 0.70) == .cheerful)
        #expect(DogMood.from(progress: 0.90) == .excited)
        #expect(DogMood.from(progress: 1.05) == .fullyHydrated)
    }
    
    // MARK: - 5. Field Stage Progression Tests
    
    @Test func testFieldStageProgression() async throws {
        #expect(FieldStage.from(progress: 0.15) == .wasteland)
        #expect(FieldStage.from(progress: 0.35) == .tinySprouts)
        #expect(FieldStage.from(progress: 0.55) == .growingPlants)
        #expect(FieldStage.from(progress: 0.75) == .ricePaddy)
        #expect(FieldStage.from(progress: 0.95) == .nearComplete)
        #expect(FieldStage.from(progress: 1.00) == .lushParadise)
    }
    
    // MARK: - 6. Data Persistence Across Relaunch Tests
    
    @Test func testDataPersistenceAcrossRelaunch() async throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        
        let storeURL = tempDir.appendingPathComponent("FieldDogWaterTest.store")
        let config = ModelConfiguration(url: storeURL)
        
        // 1. First launch: create profile & add 2 records
        do {
            let container1 = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
            let context1 = container1.mainContext
            let vm1 = HydrationViewModel(modelContext: context1)
            vm1.updateDailyGoal(2200.0)
            vm1.selectDog(DogCatalog.littleBlackDog.id)
            vm1.addWater(amountML: 350, drinkType: DrinkCatalog.defaultWater, note: "第一杯")
            vm1.addWater(amountML: 450, drinkType: DrinkCatalog.greenTea, note: "第二杯")
        }
        
        // 2. Second launch (simulating app relaunch with new container pointing to same store):
        do {
            let container2 = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
            let context2 = container2.mainContext
            let vm2 = HydrationViewModel(modelContext: context2)
            
            #expect(vm2.dailyGoalML == 2200.0)
            #expect(vm2.currentDog.id == DogCatalog.littleBlackDog.id)
            #expect(vm2.todayRecords.count == 2)
            #expect(vm2.todayTotalIntakeML == 800.0) // 350 + 450
            #expect(vm2.todayRecords.first?.note != nil)
        }
        
        // Clean up
        try? FileManager.default.removeItem(at: tempDir)
    }
    
    // MARK: - 7. Statistics Screen Calculations Tests
    
    @Test func testStatisticsCalculationsAndDistribution() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        vm.addWater(amountML: 1000, drinkType: DrinkCatalog.defaultWater)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.greenTea)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.blackCoffee)
        
        let statsVM = StatisticsViewModel()
        let distribution = statsVM.drinkDistribution(records: vm.allRecords, range: .sevenDays)
        
        #expect(distribution.count >= 3)
        let totalML = distribution.reduce(0.0) { $0 + $1.totalML }
        #expect(totalML == 2000.0)
        
        let chartData = statsVM.chartData(records: vm.allRecords, dailyGoalML: 2000, range: .sevenDays)
        #expect(chartData.count == 7)
    }
    
    // MARK: - 8. Streak Calculation Tests
    
    @Test func testStreakManagerCalculations() async throws {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
              let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today) else {
            return
        }
        
        // 3 consecutive days of 2000ml
        let r1 = WaterRecord(amountML: 2000, timestamp: twoDaysAgo, drinkTypeID: "water")
        let r2 = WaterRecord(amountML: 2000, timestamp: yesterday, drinkTypeID: "water")
        let r3 = WaterRecord(amountML: 2000, timestamp: today, drinkTypeID: "water")
        
        let result = StreakManager.calculateStreak(
            records: [r1, r2, r3],
            dailyGoalML: 2000.0,
            today: today,
            calendar: calendar
        )
        
        #expect(result.currentStreak == 3)
        #expect(result.longestStreak == 3)
        #expect(result.completedDaysCount == 3)
    }
    
    // MARK: - 9. Custom Drink Creation Tests
    
    @Test func testCustomDrinkCreation() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: CustomDrink.self, configurations: config)
        let context = container.mainContext
        
        let customDrink = CustomDrink(
            name: "阿里山金萱茶",
            icon: "leaf.fill",
            category: "茶飲",
            hydrationCoefficient: 0.96
        )
        
        context.insert(customDrink)
        try context.save()
        
        let descriptor = FetchDescriptor<CustomDrink>()
        let fetched = try context.fetch(descriptor)
        
        #expect(fetched.count == 1)
        #expect(fetched.first?.name == "阿里山金萱茶")
        #expect(fetched.first?.hydrationCoefficient == 0.96)
    }
    
    // MARK: - 10. Hydration Goal Calculator Tests
    
    @Test func testHydrationGoalEstimator() async throws {
        // 60 kg moderate = 60 * 33 + 350 = 1980 + 350 = 2330 -> rounded to 2350
        let goal = HydrationCalculator.estimateDailyGoal(weightKg: 60.0, activity: .moderate)
        #expect(goal == 2350.0)
        
        // 70 kg sedentary = 70 * 33 + 0 = 2310 -> rounded to 2300
        let sedentaryGoal = HydrationCalculator.estimateDailyGoal(weightKg: 70.0, activity: .sedentary)
        #expect(sedentaryGoal == 2300.0)
    }
    
    // MARK: - 11. History Record Update & Delete Tests
    
    @Test func testHistoryRecordUpdateAndDelete() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater)
        
        var records = vm.todayRecords
        #expect(records.count == 1)
        
        if let record = records.first {
            // Update to 500ml
            vm.updateRecord(
                record: record,
                newAmount: 500,
                newTimestamp: record.timestamp,
                newDrinkTypeID: "tea",
                newNote: "測試筆記"
            )
            
            records = vm.todayRecords
            #expect(records.first?.amountML == 500.0)
            #expect(records.first?.note == "測試筆記")
            
            // Delete record
            vm.deleteRecord(record)
            records = vm.todayRecords
            #expect(records.isEmpty)
        }
    }
    
    // MARK: - 12. StoreKit Premium Paywall Logic Tests
    
    @Test func testPremiumPaywallProductDefinitions() async throws {
        #expect(StoreKitManager.monthlyID == "com.fielddogwater.premium.monthly")
        #expect(StoreKitManager.yearlyID == "com.fielddogwater.premium.yearly")
        #expect(StoreKitManager.lifetimeID == "com.fielddogwater.premium.lifetime")
        #expect(StoreKitManager.allProductIDs.count == 3)
    }
    
    // MARK: - 13. Localization Models & Display Names Tests
    
    @Test func testLocalizedEntityDisplayNames() async throws {
        let yellowDog = DogCatalog.defaultYellowDog
        #expect(!yellowDog.displayName.isEmpty)
        #expect(!yellowDog.displayDescription.isEmpty)
        #expect(yellowDog.englishName == "Wang Chai (Yellow Dog)")
        
        let paddyField = FieldCatalog.defaultField
        #expect(!paddyField.displayName.isEmpty)
        #expect(!paddyField.displayDescription.isEmpty)
        #expect(paddyField.englishName == "Morning Paddy Field")
        
        let defaultWater = DrinkCatalog.defaultWater
        #expect(!defaultWater.displayName.isEmpty)
        #expect(defaultWater.englishName == "Water")
        
        let teaCategory = DrinkCategory.tea
        #expect(!teaCategory.title.isEmpty)
        
        let firstDrinkAch = AchievementCatalog.allAchievements.first
        #expect(firstDrinkAch != nil)
        #expect(!firstDrinkAch!.displayName.isEmpty)
        #expect(!firstDrinkAch!.displayDescription.isEmpty)
        
        let firstChallenge = ChallengeCatalog.allChallenges.first
        #expect(firstChallenge != nil)
        #expect(!firstChallenge!.displayName.isEmpty)
        #expect(!firstChallenge!.displayDescription.isEmpty)
    }
    
    // MARK: - 14. Localization Semantic Keys Formatting Tests
    
    @Test func testLocalizationSemanticKeysAndPluralization() async throws {
        let streakFormat = String(localized: "unit_streak_days_format")
        let formattedSingle = String.localizedStringWithFormat(streakFormat, 1)
        let formattedMultiple = String.localizedStringWithFormat(streakFormat, 7)
        #expect(!formattedSingle.isEmpty)
        #expect(!formattedMultiple.isEmpty)
        
        let challengeDaysFormat = String(localized: "unit_challenge_days_format")
        let formattedChallenge = String.localizedStringWithFormat(challengeDaysFormat, 3, 7)
        #expect(!formattedChallenge.isEmpty)
        
        let unlockedFormat = String(localized: "unit_unlocked_count_format")
        let formattedUnlocked = String.localizedStringWithFormat(unlockedFormat, 5, 12)
        #expect(!formattedUnlocked.isEmpty)
        
        let todayTitle = String(localized: "tab_today")
        #expect(!todayTitle.isEmpty)
        
        let fieldTitle = String(localized: "tab_field")
        #expect(!fieldTitle.isEmpty)
        
        let dogTitle = String(localized: "tab_dogs")
        #expect(!dogTitle.isEmpty)
        
        let statsTitle = String(localized: "tab_statistics")
        #expect(!statsTitle.isEmpty)
    }
    
    // MARK: - 15. Free Tier Availability & Gating Tests
    
    @Test func testStoreKitFreeTierAvailabilityAndGating() async throws {
        // 1. Free tier dog count >= 2
        #expect(DogCatalog.freeDogs.count >= 2)
        #expect(DogCatalog.freeDogs.contains { $0.id == DogCatalog.defaultYellowDog.id })
        #expect(DogCatalog.freeDogs.contains { $0.id == DogCatalog.littleBlackDog.id })
        
        // 2. Free tier field scenes count >= 2
        #expect(FieldCatalog.freeFields.count >= 2)
        #expect(FieldCatalog.freeFields.contains { $0.id == FieldCatalog.defaultField.id })
        
        // 3. Free tier drinks
        #expect(DrinkCatalog.freeDrinks.count >= 3)
        
        // 4. Pro items require premium
        let proDogs = DogCatalog.allDogs.filter { $0.premiumRequired }
        #expect(!proDogs.isEmpty)
        
        let proFields = FieldCatalog.allFields.filter { $0.premiumRequired }
        #expect(!proFields.isEmpty)
        
        let proDrinks = DrinkCatalog.allDrinks.filter { $0.premiumRequired }
        #expect(!proDrinks.isEmpty)
    }
    
    // MARK: - 16. StoreKit Entitlement Logic Verification Tests
    
    @Test func testStoreKitEntitlementEvaluationLogic() async throws {
        let storeManager = StoreKitManager.shared
        
        // Ensure default state evaluates accurately
        await storeManager.updatePurchasedProducts()
        
        // When unlocked is set (e.g. active subscription or lifetime)
        storeManager.setDebugPremiumState(unlocked: true)
        #expect(storeManager.isPremiumUnlocked)
        
        // When reset to free tier
        storeManager.setDebugPremiumState(unlocked: false)
        #expect(!storeManager.isPremiumUnlocked)
    }
    
    // MARK: - 17. Medical Disclaimer & General Estimate Positioning Tests
    
    @Test func testMedicalDisclaimerAndGeneralEstimatePositioning() async throws {
        let disclaimer = HydrationCalculator.medicalDisclaimer
        #expect(!disclaimer.isEmpty)
        // Verify estimate calculation is bounded and safe
        let minGoal = HydrationCalculator.estimateDailyGoal(weightKg: 20.0, activity: .sedentary)
        #expect(minGoal >= 1200.0)
        let maxGoal = HydrationCalculator.estimateDailyGoal(weightKg: 200.0, activity: .veryActive)
        #expect(maxGoal <= 4500.0)
    }
    
    // MARK: - 18. Local Data Reset (User Control & Deletion) Tests
    
    @Test func testLocalDataResetFunctionality() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        
        // Add sample data
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater)
        vm.addCustomDrink(name: "Test Juice", icon: "cup.and.saucer", category: "juice", coefficient: 0.9)
        #expect(vm.allRecords.count == 1)
        #expect(vm.customDrinks.count == 1)
        
        // Execute reset
        vm.resetAllLocalData()
        
        #expect(vm.allRecords.isEmpty)
        #expect(vm.todayRecords.isEmpty)
        #expect(vm.customDrinks.isEmpty)
        #expect(vm.unlockedAchievements.isEmpty)
        #expect(vm.todayTotalIntakeML == 0.0)
        #expect(vm.progress == 0.0)
        #expect(vm.dailyGoalML == 2000.0)
    }
    
    // MARK: - 19. HealthKit Denial and Graceful Handling Tests
    
    @Test func testHealthKitGracefulDenialAndSafeExecution() async throws {
        let hk = HealthKitManager.shared
        // On simulator / device, saving water when unauthorized must return false and not crash
        if hk.status != .authorized {
            let saved = await hk.saveWater(amountML: 250)
            #expect(!saved)
            let todayHK = await hk.fetchTodayWaterIntake()
            #expect(todayHK == 0.0)
        }
    }
    
    // MARK: - 20. Notification Scheduling, Reminders, and Cancellation Tests
    
    @Test func testNotificationSchedulingAndCancellation() async throws {
        let nm = NotificationManager.shared
        #expect(!nm.reminderSlots.isEmpty)
        
        // Ensure slots have valid hour and minute
        for slot in nm.reminderSlots {
            #expect(slot.hour >= 0 && slot.hour <= 23)
            #expect(slot.minute >= 0 && slot.minute <= 59)
            #expect(!slot.timeFormatted.isEmpty)
        }
        
        // Cancel all should execute safely
        nm.cancelAllReminders()
    }
    
    @Test func testReminderIntervalsAndSlotGeneration() async throws {
        let nm = NotificationManager.shared
        
        // 1 Hour interval
        nm.intervalMinutes = 60
        nm.rebuildSlots()
        #expect(!nm.reminderSlots.isEmpty)
        
        // 30 Minutes interval
        nm.intervalMinutes = 30
        nm.rebuildSlots()
        #expect(!nm.reminderSlots.isEmpty)
        
        // Verify every slot format
        for slot in nm.reminderSlots {
            #expect(slot.timeFormatted.count == 5) // "HH:mm"
        }
    }
    
    @Test func testQuietHoursFilteringLogic() async throws {
        let nm = NotificationManager.shared
        
        // Normal quiet range (13:00 to 14:00)
        #expect(nm.isInQuietHours(hour: 13, minute: 30, qStartH: 13, qStartM: 0, qEndH: 14, qEndM: 0))
        #expect(!nm.isInQuietHours(hour: 14, minute: 30, qStartH: 13, qStartM: 0, qEndH: 14, qEndM: 0))
        
        // Midnight spanning quiet range (22:00 to 07:00)
        #expect(nm.isInQuietHours(hour: 23, minute: 0, qStartH: 22, qStartM: 0, qEndH: 7, qEndM: 0))
        #expect(nm.isInQuietHours(hour: 6, minute: 30, qStartH: 22, qStartM: 0, qEndH: 7, qEndM: 0))
        #expect(!nm.isInQuietHours(hour: 12, minute: 0, qStartH: 22, qStartM: 0, qEndH: 7, qEndM: 0))
        #expect(!nm.isInQuietHours(hour: 7, minute: 0, qStartH: 22, qStartM: 0, qEndH: 7, qEndM: 0))
    }
    
    @Test func testNextReminderCalculation() async throws {
        let nm = NotificationManager.shared
        nm.notificationsEnabled = true
        let formatted = nm.nextReminderFormatted
        #expect(!formatted.isEmpty)
    }
    
    // MARK: - 21. Coat Colors and Ear Types Localization Tests
    
    @Test func testDogCoatColorAndEarTypeTitles() async throws {
        for color in DogCoatColor.allCases {
            #expect(!color.title.isEmpty)
        }
        for ear in DogEarType.allCases {
            #expect(!ear.title.isEmpty)
        }
    }
    
    // MARK: - 22. Privacy Policy & Compliance Keys Tests
    
    @Test func testPrivacyPolicyAndComplianceStringKeys() async throws {
        let keys = [
            "privacy_policy_title",
            "privacy_section_overview_title",
            "privacy_section_storage_title",
            "privacy_section_healthkit_title",
            "privacy_section_notifications_title",
            "privacy_section_storekit_title",
            "privacy_section_tracking_title",
            "privacy_section_deletion_title",
            "privacy_section_contact_title",
            "settings_section_data_management",
            "settings_reset_data_button",
            "settings_reset_data_footer",
            "paywall_subscription_terms_notice"
        ]
        for key in keys {
            let localized = String(localized: String.LocalizationValue(key))
            #expect(!localized.isEmpty)
        }
    }
    
    // MARK: - 23. Dog Style Selection, Premium Skin & Persistence Tests
    
    @Test func testDogStyleSelectionAndPremiumPersistence() async throws {
        // 1. Premium Orange Chibi Dog Definition
        let proDog = DogCatalog.premiumOrangeChibiDog
        #expect(proDog.id == "dog_orange_chibi")
        #expect(proDog.premiumRequired == true)
        #expect(proDog.unlockedByDefault == false)
        #expect(proDog.rarity == .legendary)
        #expect(proDog.isChibi3DStyle == true)
        #expect(proDog.assetImageName == "DogHeroHappy")
        
        // 2. Default Free Dog Definition
        let freeDog = DogCatalog.defaultYellowDog
        #expect(freeDog.id == "dog_yellow")
        #expect(freeDog.premiumRequired == false)
        #expect(freeDog.unlockedByDefault == true)
        #expect(freeDog.isChibi3DStyle == false)
        
        // 3. Selection & Persistence in ModelContext
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        #expect(vm.currentDog.id == DogCatalog.defaultYellowDog.id)
        
        // Select Premium Dog
        vm.selectDog(proDog.id)
        #expect(vm.currentDog.id == "dog_orange_chibi")
        #expect(vm.currentDog.isChibi3DStyle == true)
        #expect(vm.userProfile?.dogID == "dog_orange_chibi")
        
        // Switch back to free dog
        vm.selectDog(DogCatalog.littleBlackDog.id)
        #expect(vm.currentDog.id == "dog_black")
        #expect(vm.currentDog.isChibi3DStyle == false)
        #expect(vm.userProfile?.dogID == "dog_black")
    }
    
    // MARK: - 24. Comprehensive Statistics Calculations & Edge Cases
    
    @Test func testComprehensiveStatisticsCalculationsAndEdgeCases() async throws {
        let statsVM = StatisticsViewModel()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // 1. Edge Case: Empty Records
        let emptyRecords: [WaterRecord] = []
        #expect(statsVM.averageDailyIntake(records: emptyRecords, range: .sevenDays) == 0.0)
        #expect(statsVM.goalCompletionRate(records: emptyRecords, dailyGoalML: 2000.0, range: .sevenDays) == 0.0)
        #expect(statsVM.highestDailyIntake(records: emptyRecords, range: .sevenDays) == 0.0)
        #expect(statsVM.completedDaysCount(records: emptyRecords, dailyGoalML: 2000.0, range: .sevenDays) == 0)
        #expect(statsVM.fieldGrowthContribution(records: emptyRecords, dailyGoalML: 2000.0, range: .sevenDays) == 0)
        let emptyStreak = statsVM.calculatedStreak(records: emptyRecords, dailyGoalML: 2000.0)
        #expect(emptyStreak.current == 0)
        #expect(emptyStreak.longest == 0)
        
        // 2. Synthetic Multi-Day Data Generation
        var records: [WaterRecord] = []
        
        // Day 0 (Today): 2,200 ml (Goal Reached)
        records.append(WaterRecord(amountML: 1200, timestamp: today.addingTimeInterval(3600 * 9), drinkTypeID: "water", hydrationAmountML: 1200))
        records.append(WaterRecord(amountML: 1000, timestamp: today.addingTimeInterval(3600 * 14), drinkTypeID: "water", hydrationAmountML: 1000))
        
        // Day -1 (Yesterday): 2,500 ml (Goal Reached, Highest Day)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        records.append(WaterRecord(amountML: 2500, timestamp: yesterday.addingTimeInterval(3600 * 10), drinkTypeID: "water", hydrationAmountML: 2500))
        
        // Day -2 (2 days ago): 1,500 ml (Goal NOT Reached)
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!
        records.append(WaterRecord(amountML: 1500, timestamp: twoDaysAgo.addingTimeInterval(3600 * 11), drinkTypeID: "water", hydrationAmountML: 1500))
        
        // Day -3 (3 days ago): 2,000 ml (Goal Reached)
        let threeDaysAgo = calendar.date(byAdding: .day, value: -3, to: today)!
        records.append(WaterRecord(amountML: 2000, timestamp: threeDaysAgo.addingTimeInterval(3600 * 12), drinkTypeID: "water", hydrationAmountML: 2000))
        
        // 3. Calculation Verifications
        let chart = statsVM.chartData(records: records, dailyGoalML: 2000.0, range: .sevenDays)
        #expect(chart.count == 7)
        
        // Total across 7 days: 2200 + 2500 + 1500 + 2000 = 8200 ml -> Avg = 8200 / 7 = 1171.42 ml
        let avg = statsVM.averageDailyIntake(records: records, range: .sevenDays)
        #expect(abs(avg - (8200.0 / 7.0)) < 0.01)
        
        // Highest Daily Intake = 2,500 ml
        let highest = statsVM.highestDailyIntake(records: records, range: .sevenDays)
        #expect(highest == 2500.0)
        
        // Goal Reached Days Count: 3 days (Today, Yesterday, 3 days ago)
        let completed = statsVM.completedDaysCount(records: records, dailyGoalML: 2000.0, range: .sevenDays)
        #expect(completed == 3)
        
        // Goal Completion Rate = 3 / 7 * 100 = 42.857%
        let rate = statsVM.goalCompletionRate(records: records, dailyGoalML: 2000.0, range: .sevenDays)
        #expect(abs(rate - (3.0 / 7.0 * 100.0)) < 0.01)
        
        // Field Growth Contribution = 3 * 4% = 12%
        let growth = statsVM.fieldGrowthContribution(records: records, dailyGoalML: 2000.0, range: .sevenDays)
        #expect(growth == 12)
        
        // Streak: Today (2200) + Yesterday (2500) = 2 days consecutive
        let streak = statsVM.calculatedStreak(records: records, dailyGoalML: 2000.0)
        #expect(streak.current == 2)
        #expect(streak.longest >= 2)
        
        // 4. Free vs Premium Time Range Gating Verification
        #expect(StatsTimeRange.sevenDays.premiumRequired == false)
        #expect(StatsTimeRange.thirtyDays.premiumRequired == true)
        #expect(StatsTimeRange.lifetime.premiumRequired == true)
    }
    
    // MARK: - 25. Deterministic Dog Unlocking & Field Stage Milestones
    
    @Test func testDeterministicDogUnlockingAndFieldMilestones() async throws {
        // 1. Field Growth Stage Progression (0%, 25%, 50%, 75%, 100%)
        #expect(FieldStage.from(progress: 0.0) == .wasteland)
        #expect(FieldStage.from(progress: 0.15) == .wasteland)
        #expect(FieldStage.from(progress: 0.25) == .tinySprouts)
        #expect(FieldStage.from(progress: 0.50) == .growingPlants)
        #expect(FieldStage.from(progress: 0.75) == .ricePaddy)
        #expect(FieldStage.from(progress: 0.85) == .nearComplete)
        #expect(FieldStage.from(progress: 1.0) == .lushParadise)
        #expect(FieldStage.from(progress: 1.5) == .lushParadise)
        
        // 2. Deterministic Dog Catalog
        let freeDogs = DogCatalog.freeDogs
        #expect(freeDogs.count >= 6)
        for dog in freeDogs {
            #expect(dog.unlockedByDefault == true)
            #expect(dog.premiumRequired == false)
        }
        
        // 3. ViewModel Dog Count Helper
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        
        let storeManager = StoreKitManager.shared
        storeManager.setDebugPremiumState(unlocked: false)
        #expect(vm.unlockedDogsCount == DogCatalog.freeDogs.count)
        #expect(vm.totalDogsCount == DogCatalog.allDogs.count)
        
        storeManager.setDebugPremiumState(unlocked: true)
        #expect(vm.unlockedDogsCount == DogCatalog.allDogs.count)
        
        // Reset debug state
        storeManager.setDebugPremiumState(unlocked: false)
    }
}
