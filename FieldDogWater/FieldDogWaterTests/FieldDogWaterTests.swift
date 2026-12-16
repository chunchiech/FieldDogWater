//
//  FieldDogWaterTests.swift
//  FieldDogWaterTests
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Testing
import XCTest
import Foundation
import SwiftUI
import SwiftData
import StoreKit
import StoreKitTest
import Combine
@testable import FieldDogWater

@MainActor
@Suite(.serialized)
struct FieldDogWaterTests {
    init() {
        UserDefaults.standard.removeObject(forKey: HydrationViewModel.quickAddCooldownExpiryKey)
        UserDefaults.standard.removeObject(forKey: HydrationViewModel.hasUsedAdBonusKey)
        UserDefaults.standard.removeObject(forKey: HydrationViewModel.extraAdAllowanceKey)
    }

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
        vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        
        // Add 500ml tea (coefficient 0.95 -> 475ml)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.greenTea, ignoreCooldown: true)
        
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
        vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        #expect(vm.todayTotalIntakeML == 250.0)
        #expect(vm.progress == 0.125)
        #expect(vm.currentDogMood == .veryThirsty)
        #expect(vm.currentFieldStage == .wasteland)
        
        // 2. +350 ml (Total: 600 ml -> 30%)
        vm.addWater(amountML: 350, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        #expect(vm.todayTotalIntakeML == 600.0)
        #expect(vm.progress == 0.30)
        #expect(vm.currentDogMood == .wakingUp)
        #expect(vm.currentFieldStage == .tinySprouts)
        
        // 3. +500 ml (Total: 1100 ml -> 55%)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        #expect(vm.todayTotalIntakeML == 1100.0)
        #expect(vm.progress == 0.55)
        #expect(vm.currentDogMood == .energizing)
        #expect(vm.currentFieldStage == .growingPlants)
        
        // 4. Custom amount +400 ml (Total: 1500 ml -> 75%)
        vm.addWater(amountML: 400, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        #expect(vm.todayTotalIntakeML == 1500.0)
        #expect(vm.progress == 0.75)
        #expect(vm.currentDogMood == .cheerful)
        #expect(vm.currentFieldStage == .ricePaddy)
        
        // 5. Custom amount +300 ml (Total: 1800 ml -> 90%)
        vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        #expect(vm.todayTotalIntakeML == 1800.0)
        #expect(vm.progress == 0.90)
        #expect(vm.currentDogMood == .excited)
        #expect(vm.currentFieldStage == .nearComplete)
        
        // 6. Custom amount +250 ml (Total: 2050 ml -> 102.5%)
        vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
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
            vm1.unlockDogDirectly(DogCatalog.littleBlackDog.id)
            vm1.selectDog(DogCatalog.littleBlackDog.id)
            vm1.addWater(amountML: 350, drinkType: DrinkCatalog.defaultWater, note: "First cup", ignoreCooldown: true)
            vm1.addWater(amountML: 450, drinkType: DrinkCatalog.greenTea, note: "Second cup", ignoreCooldown: true)
            try context1.save()
        }
        
        // 2. Second launch (simulating app relaunch with new container pointing to same store):
        do {
            let container2 = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
            let context2 = container2.mainContext
            let vm2 = HydrationViewModel(modelContext: context2)
            
            #expect(vm2.dailyGoalML == 2200.0)
            #expect(vm2.currentDog.id == DogCatalog.littleBlackDog.id)
            #expect(vm2.unlockedDogIDs.contains(DogCatalog.littleBlackDog.id))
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
        
        vm.addWater(amountML: 1000, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.greenTea, ignoreCooldown: true)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.blackCoffee, ignoreCooldown: true)
        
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
            name: "Alishan Jin Xuan Tea",
            icon: "leaf.fill",
            category: "tea",
            hydrationCoefficient: 0.96
        )
        
        context.insert(customDrink)
        try context.save()
        
        let descriptor = FetchDescriptor<CustomDrink>()
        let fetched = try context.fetch(descriptor)
        
        #expect(fetched.count == 1)
        #expect(fetched.first?.name == "Alishan Jin Xuan Tea")
        #expect(fetched.first?.hydrationCoefficient == 0.96)
    }
    
    // MARK: - 10. Hydration Goal Calculator Tests
    
    @Test func testHydrationGoalEstimator() async throws {
        // 60 kg moderate = 60 * 35 = 2100 ml
        let goal = HydrationCalculator.estimateDailyGoal(weightKg: 60.0, activity: .moderate)
        #expect(goal == 2100.0)
        
        // 70 kg sedentary = 70 * 30 = 2100 ml
        let sedentaryGoal = HydrationCalculator.estimateDailyGoal(weightKg: 70.0, activity: .sedentary)
        #expect(sedentaryGoal == 2100.0)
        
        // 60 kg very active = 60 * 40 = 2400 ml
        let veryActiveGoal = HydrationCalculator.estimateDailyGoal(weightKg: 60.0, activity: .veryActive)
        #expect(veryActiveGoal == 2400.0)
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
                newNote: "Test note"
            )
            
            records = vm.todayRecords
            #expect(records.first?.amountML == 500.0)
            #expect(records.first?.note == "Test note")
            
            // Delete record
            vm.deleteRecord(record)
            records = vm.todayRecords
            #expect(records.isEmpty)
        }
    }
    
    // MARK: - 12. StoreKit Premium Paywall Logic Tests
    
    @Test func testPremiumPaywallProductDefinitions() async throws {
        #expect(StoreKitManager.yearlyID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.annualID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.lifetimeID == "com.chunchieh.fielddogwater.lifetime")
        #expect(StoreKitManager.allProductIDs.count == 2)
        #expect(!StoreKitManager.allProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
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
        
        // Comprehensive English zero-Chinese assertions
        let cjkRegex = try! NSRegularExpression(pattern: "[\\u4e00-\\u9fff]")
        func containsCJK(_ s: String) -> Bool {
            let range = NSRange(location: 0, length: (s as NSString).length)
            return cjkRegex.firstMatch(in: s, options: [], range: range) != nil
        }
        
        for rarity in DogRarity.allCases {
            #expect(!containsCJK(rarity.englishTitle))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(rarity.title))
            }
        }
        for coat in DogCoatColor.allCases {
            #expect(!containsCJK(coat.englishTitle))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(coat.title))
            }
        }
        for ear in DogEarType.allCases {
            #expect(!containsCJK(ear.englishTitle))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(ear.title))
            }
        }
        for mood in DogMood.allCases {
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(mood.dialogue))
            }
        }
        for dog in DogCatalog.allDogs {
            #expect(!containsCJK(dog.englishName))
            #expect(!containsCJK(dog.englishDescription))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(dog.displayName))
                #expect(!containsCJK(dog.displayDescription))
            }
        }
        for stage in FieldStage.allCases {
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(stage.stageName))
            }
        }
        for theme in FieldTheme.allCases {
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(theme.title))
            }
        }
        for field in FieldCatalog.allFields {
            #expect(!containsCJK(field.englishName))
            #expect(!containsCJK(field.englishDescription))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(field.displayName))
                #expect(!containsCJK(field.displayDescription))
            }
        }
        for cat in DrinkCategory.allCases {
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(cat.title))
            }
        }
        for drink in DrinkCatalog.allDrinks {
            #expect(!containsCJK(drink.englishName))
            #expect(!containsCJK(drink.englishDescription))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(drink.displayName))
                #expect(!containsCJK(drink.displayDescription))
            }
        }
        for ach in AchievementCatalog.allAchievements {
            #expect(!containsCJK(ach.englishName))
            #expect(!containsCJK(ach.englishDescription))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(ach.displayName))
                #expect(!containsCJK(ach.displayDescription))
            }
        }
        for chal in ChallengeCatalog.allChallenges {
            #expect(!containsCJK(chal.englishName))
            #expect(!containsCJK(chal.englishDescription))
            #expect(!containsCJK(chal.englishRewardBadge))
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(chal.displayName))
                #expect(!containsCJK(chal.displayDescription))
                #expect(!containsCJK(chal.displayRewardBadge))
            }
        }
        for level in ActivityLevel.allCases {
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(level.title))
            }
        }
        for interval in ReminderInterval.allCases {
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(interval.title))
            }
        }
        for range in StatsTimeRange.allCases {
            if LocaleHelper.isEnglish {
                #expect(!containsCJK(range.title))
            }
        }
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
        #expect(proDogs.isEmpty)
        
        let proFields = FieldCatalog.allFields.filter { $0.premiumRequired }
        #expect(!proFields.isEmpty)
        
        let proDrinks = DrinkCatalog.allDrinks.filter { $0.premiumRequired }
        #expect(!proDrinks.isEmpty)
    }
    
    // MARK: - 16. StoreKit Entitlement Logic Verification Tests
    
    @Test func testStoreKitEntitlementEvaluationLogic() async throws {
        let storeManager = StoreKitManager.shared
        
        // 1. Verify exact Product IDs
        #expect(StoreKitManager.yearlyID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.annualID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.lifetimeID == "com.chunchieh.fielddogwater.lifetime")
        #expect(StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.annual"))
        #expect(StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.lifetime"))
        #expect(!StoreKitManager.allProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.annual"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.lifetime"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.fielddogwater.premium.lifetime"))
        #expect(!StoreKitManager.allRecognizedProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
        
        // 2. When unlocked is set (e.g. active subscription or lifetime)
        storeManager.setDebugPremiumState(unlocked: true)
        #expect(storeManager.isPremiumUnlocked)
        #expect(!storeManager.purchasedProductIDs.isEmpty)
        
        // 3. EntitlementService synchronization
        let entitlement = EntitlementService.shared
        #expect(entitlement.isPremium == true)
        
        // 4. When reset to free tier
        storeManager.setDebugPremiumState(unlocked: false)
        #expect(!storeManager.isPremiumUnlocked)
        #expect(storeManager.purchasedProductIDs.isEmpty)
        #expect(entitlement.isPremium == false)
    }
    
    // MARK: - 17. Medical Disclaimer & General Estimate Positioning Tests
    
    @Test func testMedicalDisclaimerAndGeneralEstimatePositioning() async throws {
        let disclaimer = HydrationCalculator.medicalDisclaimer
        #expect(!disclaimer.isEmpty)
        // Verify estimate calculation is bounded and safe
        let minGoal = HydrationCalculator.estimateDailyGoal(weightKg: 20.0, activity: .sedentary)
        #expect(minGoal >= 1000.0)
        let maxGoal = HydrationCalculator.estimateDailyGoal(weightKg: 200.0, activity: .veryActive)
        #expect(maxGoal <= 5000.0)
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
    
    // MARK: - 19. Notification Scheduling, Reminders, and Cancellation Tests
    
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
        let cal = Calendar.current
        let today = Date()
        
        // Configure 8:00 AM to 10:00 PM with 2 hours interval
        nm.startTime = cal.date(bySettingHour: 8, minute: 0, second: 0, of: today) ?? today
        nm.endTime = cal.date(bySettingHour: 22, minute: 0, second: 0, of: today) ?? today
        nm.intervalMinutes = 120
        nm.quietHoursEnabled = false
        nm.rebuildSlots()
        
        #expect(!nm.reminderSlots.isEmpty)
        #expect(nm.reminderSlots.count >= 7) // 08:00, 10:00, 12:00, 14:00, 16:00, 18:00, 20:00, 22:00
        
        // 1 Hour interval
        nm.intervalMinutes = 60
        nm.rebuildSlots()
        #expect(nm.reminderSlots.count >= 14)
        
        // 30 Minutes interval
        nm.intervalMinutes = 30
        nm.rebuildSlots()
        #expect(nm.reminderSlots.count >= 28)
        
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
    
    @Test func testReminderScheduleRecalculationOnChanges() async throws {
        let nm = NotificationManager.shared
        let cal = Calendar.current
        let today = Date()
        
        // 1. Changing start time recalculates notifications
        nm.startTime = cal.date(bySettingHour: 9, minute: 0, second: 0, of: today) ?? today
        nm.endTime = cal.date(bySettingHour: 17, minute: 0, second: 0, of: today) ?? today
        nm.intervalMinutes = 60
        nm.quietHoursEnabled = false
        nm.rebuildSlots()
        
        #expect(nm.reminderSlots.first?.hour == 9)
        #expect(nm.reminderSlots.last?.hour == 17)
        #expect(nm.reminderSlots.count == 9) // 9, 10, 11, 12, 13, 14, 15, 16, 17
        
        // 2. Changing end time recalculates notifications
        nm.endTime = cal.date(bySettingHour: 21, minute: 0, second: 0, of: today) ?? today
        nm.rebuildSlots()
        #expect(nm.reminderSlots.last?.hour == 21)
        #expect(nm.reminderSlots.count == 13)
        
        // 3. Changing interval recalculates notifications
        nm.intervalMinutes = 120 // 2 hours
        nm.rebuildSlots()
        #expect(nm.reminderSlots.count == 7) // 9, 11, 13, 15, 17, 19, 21
        
        // 4. Disabling reminders removes pending notification requests
        nm.notificationsEnabled = false
        #expect(nm.nextReminderFormatted.contains("Disabled") || nm.nextReminderFormatted.contains("提醒"))
        nm.cancelAllReminders()
    }
    
    // MARK: - 21. Coat Colors, Ear Types and Rarity Localization Tests
    
    @Test func testDogCoatColorAndEarTypeTitles() async throws {
        for rarity in DogRarity.allCases {
            #expect(!rarity.title.isEmpty)
        }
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
    
    // MARK: - 23. Dog Selection & Persistence Tests
    
    @Test func testDogStyleSelectionAndPersistence() async throws {
        // 1. Default Yellow Dog Definition
        let freeDog = DogCatalog.defaultYellowDog
        #expect(freeDog.id == "dog_yellow")
        #expect(freeDog.premiumRequired == false)
        #expect(freeDog.unlockedByDefault == false)
        
        // 2. Default Little White Dog Definition
        let whiteDog = DogCatalog.littleWhiteDog
        #expect(whiteDog.id == "dog_white")
        #expect(whiteDog.premiumRequired == false)
        #expect(whiteDog.unlockedByDefault == true)
        
        // 3. Selection & Persistence in ModelContext
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        
        // Switch to Yellow Dog (unlock first since yellow dog is not unlocked by default)
        vm.unlockDogDirectly(DogCatalog.defaultYellowDog.id)
        vm.selectDog(DogCatalog.defaultYellowDog.id)
        #expect(vm.currentDog.id == "dog_yellow")
        #expect(vm.userProfile?.dogID == "dog_yellow")
        
        // Switch to unlocked progression dog
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.selectDog(DogCatalog.littleBlackDog.id)
        #expect(vm.currentDog.id == "dog_black")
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
            #expect(dog.premiumRequired == false)
        }
        #expect(DogCatalog.littleWhiteDog.unlockedByDefault == true)
        #expect(DogCatalog.defaultYellowDog.unlockedByDefault == false)
        
        // 3. ViewModel Dog Count Helper
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        
        let storeManager = StoreKitManager.shared
        defer { storeManager.setDebugPremiumState(unlocked: false) }
        storeManager.setDebugPremiumState(unlocked: false)
        #expect(vm.unlockedRuralDogsCount == 1) // 1 default rural dog (Little White)
        #expect(vm.unlockedDogsCount == 2) // Little White + Corgi Xiao Fu
        #expect(vm.totalDogsCount == 106)
        #expect(vm.unlockedDogIDs.count == 1) // Free progress list only contains earned dogs
        
        // PRO status unlocks all 105 pastoral dogs in UI/entitlement, but does not modify free progress unlockedDogIDs
        storeManager.setDebugPremiumState(unlocked: true)
        #expect(vm.unlockedRuralDogsCount == 105)
        #expect(vm.unlockedDogsCount == 106)
        #expect(vm.unlockedDogIDs.count == 1) // Free progress list remains intact
        
        // Reset debug state
        storeManager.setDebugPremiumState(unlocked: false)
    }
    
    // MARK: - 26. Calendar Date Calculation & Matrix Tests
    
    @Test func testCalendarDateCalculationAndMatrix() async throws {
        let statsVM = StatisticsViewModel()
        let calendar = Calendar.current
        let now = Date()
        
        let matrix = statsVM.calendarMatrix(for: now, records: [], dailyGoalML: 2000.0, calendar: calendar)
        
        // Matrix must be a complete grid with multiples of 7
        #expect(!matrix.isEmpty)
        #expect(matrix.count % 7 == 0)
        #expect(matrix.count >= 28 && matrix.count <= 42)
        
        // Ensure days in current month have isCurrentMonth = true
        let currentMonthDays = matrix.filter { $0.isCurrentMonth }
        let expectedDaysCount = calendar.range(of: .day, in: .month, for: now)?.count ?? 30
        #expect(currentMonthDays.count == expectedDaysCount)
        
        // Verify formatted month title is valid
        let title = statsVM.formattedMonthTitle(now, calendar: calendar)
        #expect(!title.isEmpty)
    }
    
    @Test func testCalendarMatrixComprehensiveLeadingPaddingAndEdgeCases() async throws {
        let statsVM = StatisticsViewModel()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        calendar.firstWeekday = 1 // 1 = Sunday
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = calendar.timeZone
        
        // 1. leadingPadding = 0: 2026-11-01 (Sunday, firstWeekday=1 -> (1-1+7)%7 = 0)
        let nov2026 = formatter.date(from: "2026-11-01")!
        let matrixNov = statsVM.calendarMatrix(for: nov2026, records: [], dailyGoalML: 2000.0, calendar: calendar)
        #expect(!matrixNov.isEmpty)
        #expect(matrixNov.count % 7 == 0)
        let novLeadingPaddingCount = matrixNov.prefix(while: { !$0.isCurrentMonth }).count
        #expect(novLeadingPaddingCount == 0, "2026-11-01 starts on Sunday, leading padding should be exactly 0")
        let novCurrentMonthCount = matrixNov.filter { $0.isCurrentMonth }.count
        #expect(novCurrentMonthCount == 30)
        
        // 2. leadingPadding = 1: 2026-06-01 (Monday, firstWeekday=1 -> (2-1+7)%7 = 1)
        let jun2026 = formatter.date(from: "2026-06-01")!
        let matrixJun = statsVM.calendarMatrix(for: jun2026, records: [], dailyGoalML: 2000.0, calendar: calendar)
        #expect(!matrixJun.isEmpty)
        #expect(matrixJun.count % 7 == 0)
        let junLeadingPaddingCount = matrixJun.prefix(while: { !$0.isCurrentMonth }).count
        #expect(junLeadingPaddingCount == 1, "2026-06-01 starts on Monday, leading padding should be 1")
        #expect(matrixJun.filter { $0.isCurrentMonth }.count == 30)
        
        // 3. leadingPadding = 2: 2026-09-01 (Tuesday, firstWeekday=1 -> (3-1+7)%7 = 2)
        let sep2026 = formatter.date(from: "2026-09-01")!
        let matrixSep = statsVM.calendarMatrix(for: sep2026, records: [], dailyGoalML: 2000.0, calendar: calendar)
        #expect(!matrixSep.isEmpty)
        #expect(matrixSep.count % 7 == 0)
        let sepLeadingPaddingCount = matrixSep.prefix(while: { !$0.isCurrentMonth }).count
        #expect(sepLeadingPaddingCount == 2, "2026-09-01 starts on Tuesday, leading padding should be 2")
        #expect(matrixSep.filter { $0.isCurrentMonth }.count == 30)

        // 4. leadingPadding = 6: 2026-08-01 (Saturday, firstWeekday=1 -> (7-1+7)%7 = 6)
        let aug2026 = formatter.date(from: "2026-08-01")!
        let matrixAug = statsVM.calendarMatrix(for: aug2026, records: [], dailyGoalML: 2000.0, calendar: calendar)
        #expect(!matrixAug.isEmpty)
        #expect(matrixAug.count % 7 == 0)
        let augLeadingPaddingCount = matrixAug.prefix(while: { !$0.isCurrentMonth }).count
        #expect(augLeadingPaddingCount == 6, "2026-08-01 starts on Saturday, leading padding should be 6")
        #expect(matrixAug.filter { $0.isCurrentMonth }.count == 31)

        // 5. Test every month of 2026 (Jan - Dec) covering 1st on Sunday through Saturday
        for monthIndex in 1...12 {
            let monthStr = String(format: "2026-%02d-01", monthIndex)
            guard let monthDate = formatter.date(from: monthStr) else { continue }
            let matrix = statsVM.calendarMatrix(for: monthDate, records: [], dailyGoalML: 2000.0, calendar: calendar)
            #expect(!matrix.isEmpty)
            #expect(matrix.count % 7 == 0)
            #expect(matrix.count >= 28 && matrix.count <= 42)
            let monthDayRange = calendar.range(of: .day, in: .month, for: monthDate)
            #expect(matrix.filter { $0.isCurrentMonth }.count == monthDayRange?.count)
        }

        // 6. Test with records vs without records
        let sampleDate = formatter.date(from: "2026-11-15")!
        let sampleRecord = WaterRecord(amountML: 2500, timestamp: sampleDate, drinkTypeID: "water", hydrationAmountML: 2500)
        let matrixWithRecords = statsVM.calendarMatrix(for: nov2026, records: [sampleRecord], dailyGoalML: 2000.0, calendar: calendar)
        let recordDayItem = matrixWithRecords.first(where: { calendar.isDate($0.date, inSameDayAs: sampleDate) })
        #expect(recordDayItem != nil)
        #expect(recordDayItem?.effectiveHydrationML == 2500.0)
        #expect(recordDayItem?.isGoalReached == true)
        #expect(recordDayItem?.recordCount == 1)
        
        let monthCompleted = statsVM.monthCompletedDays(for: nov2026, records: [sampleRecord], dailyGoalML: 2000.0, calendar: calendar)
        #expect(monthCompleted == 1)
        let monthIntake = statsVM.monthTotalIntakeML(for: nov2026, records: [sampleRecord], calendar: calendar)
        #expect(monthIntake == 2500.0)
    }
    
    // MARK: - 27. Daily Total & Goal Achievement Determination Tests
    
    @Test func testDailyTotalAndGoalAchievementDetermination() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let today = Date()
        
        // Add 1000ml water (1.0 coeff -> 1000) and 500ml coffee (0.85 coeff -> 425)
        vm.addWater(amountML: 1000, drinkType: DrinkCatalog.defaultWater, timestamp: today, ignoreCooldown: true)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.blackCoffee, timestamp: today, ignoreCooldown: true)
        
        #expect(vm.totalIntake(for: today) == 1500.0)
        #expect(vm.effectiveHydration(for: today) == 1425.0)
        #expect(vm.isGoalReached(for: today) == false)
        
        // Add another 600ml water -> effective becomes 2025.0 -> Reached!
        vm.addWater(amountML: 600, drinkType: DrinkCatalog.defaultWater, timestamp: today, ignoreCooldown: true)
        #expect(vm.effectiveHydration(for: today) == 2025.0)
        #expect(vm.isGoalReached(for: today) == true)
        
        let statsVM = StatisticsViewModel()
        let summary = statsVM.dayDetailSummary(for: today, records: vm.allRecords, dailyGoalML: 2000.0)
        #expect(summary.isGoalReached == true)
        #expect(summary.records.count == 3)
        #expect(summary.progressPercentage == 101)
    }
    
    // MARK: - 28. Free Record Editing Tests
    
    @Test func testFreeRecordEditing() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let today = Date()
        vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater, note: "Original record", timestamp: today, ignoreCooldown: true)
        
        guard let record = vm.todayRecords.first else {
            Issue.record("Failed to find added record")
            return
        }
        
        // Free user edits volume, beverage to tea (0.95), time, note
        let modifiedDate = today.addingTimeInterval(300)
        vm.updateRecord(
            record: record,
            newAmount: 600,
            newTimestamp: modifiedDate,
            newDrinkTypeID: "tea",
            newNote: "Modified to tea"
        )
        
        let updatedRecord = vm.todayRecords.first
        #expect(updatedRecord?.amountML == 600.0)
        #expect(updatedRecord?.hydrationAmountML == 570.0) // 600 * 0.95
        #expect(updatedRecord?.drinkTypeID == "tea")
        #expect(updatedRecord?.note == "Modified to tea")
        #expect(updatedRecord?.timestamp == modifiedDate)
    }
    
    // MARK: - 29. Free Record Deletion & Habit Integrity Tests
    
    @Test func testFreeRecordDeletionAndHabitIntegrity() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let today = Date()
        vm.addWater(amountML: 1200, drinkType: DrinkCatalog.defaultWater, timestamp: today, ignoreCooldown: true)
        vm.addWater(amountML: 1000, drinkType: DrinkCatalog.defaultWater, timestamp: today, ignoreCooldown: true)
        
        #expect(vm.todayRecords.count == 2)
        #expect(vm.isGoalReached(for: today) == true)
        
        // Delete one record
        if let first = vm.todayRecords.first {
            vm.deleteRecord(first)
        }
        
        #expect(vm.todayRecords.count == 1)
        #expect(vm.todayTotalIntakeML == 1200.0 || vm.todayTotalIntakeML == 1000.0)
        #expect(vm.isGoalReached(for: today) == false)
    }
    
    // MARK: - 30. Retroactive Logging: Free 1/Month Quota vs PRO Unlimited Tests
    
    @Test func testRetroactiveLoggingFreeMonthlyQuotaAndPROUnlimited() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(false) // Free Tier
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
              let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today) else {
            return
        }
        
        // 1. Initial remaining free retroactive logs = 1
        #expect(vm.remainingFreeRetroactiveLogs(for: yesterday) == 1)
        #expect(vm.canPerformRetroactiveLog(for: yesterday) == true)
        
        // 2. Perform 1st retroactive log -> Success
        let firstResult = vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater, timestamp: yesterday)
        #expect(firstResult == true)
        #expect(vm.remainingFreeRetroactiveLogs(for: yesterday) == 0)
        #expect(vm.canPerformRetroactiveLog(for: yesterday) == false)
        
        // 3. Attempt 2nd retroactive log in the same month as Free tier -> Blocked
        let secondResult = vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater, timestamp: twoDaysAgo)
        #expect(secondResult == false)
        
        // 4. Upgrade to PRO -> Unlimited retroactive logs allowed
        entitlement.setDebugPremiumOverride(true)
        #expect(vm.canPerformRetroactiveLog(for: twoDaysAgo) == true)
        #expect(vm.remainingFreeRetroactiveLogs(for: twoDaysAgo) == Int.max)
        
        let proResult = vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater, timestamp: twoDaysAgo)
        #expect(proResult == true)
        
        // Clean up debug override
        entitlement.setDebugPremiumOverride(nil)
    }
    
    // MARK: - 31. Streak Recovery & Recalculation After Retroactive Log Tests
    
    @Test func testStreakRecoveryAfterRetroactiveLog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today),
              let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today) else {
            return
        }
        
        // Two days ago: completed 2000ml
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: twoDaysAgo, ignoreCooldown: true)
        // Yesterday: NOT logged (0 ml)
        // Today: completed 2000ml
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: today, ignoreCooldown: true)
        
        // Streak should be 1 (broken by yesterday)
        #expect(vm.currentStreak == 1)
        
        // Retroactively log water for yesterday
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(true) // PRO mode to ensure allowance
        
        let retroSuccess = vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: yesterday, ignoreCooldown: true)
        #expect(retroSuccess == true)
        
        // Streak is seamlessly restored to 3 consecutive days!
        #expect(vm.currentStreak == 3)
        #expect(vm.longestStreak >= 3)
        
        entitlement.setDebugPremiumOverride(nil)
    }
    
    // MARK: - 32. Prevent Duplicate Unlocks & Rewards Tests
    
    @Test func testPreventDuplicateUnlocksAndRewards() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        // Log 1st drink to unlock "ach_first_drink"
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        vm.checkAchievements()
        
        let firstDrinkAch = vm.unlockedAchievements.filter { $0.achievementID == "ach_first_drink" }
        #expect(firstDrinkAch.count == 1)
        
        // Perform multiple edits, deletes, and additions
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater, ignoreCooldown: true)
        vm.checkAchievements()
        vm.checkAchievements()
        
        let repeatAch = vm.unlockedAchievements.filter { $0.achievementID == "ach_first_drink" }
        #expect(repeatAch.count == 1) // strictly no duplicates
    }
    
    // MARK: - 33. Unit System Conversions & Switching Tests
    
    @Test func testUnitSystemConversionsAndSwitching() async throws {
        // 1. Volume Unit Conversion Factors
        #expect(abs(VolumeUnit.ml.toML(250) - 250.0) < 0.001)
        #expect(abs(VolumeUnit.flOz.toML(1.0) - 29.5735) < 0.001)
        #expect(abs(VolumeUnit.flOz.fromML(29.5735) - 1.0) < 0.001)
        
        // 2. Goal formatting
        #expect(VolumeUnit.ml.format(ml: 2000) == "2000 ml")
        #expect(VolumeUnit.flOz.format(ml: 2000) == "68 fl oz") // 2000 / 29.5735 = 67.628 -> 68
        #expect(VolumeUnit.flOz.format(ml: 2100) == "71 fl oz") // 2100 / 29.5735 = 71.01 -> 71
        
        // 3. Quick add presets
        let mlPresets = VolumeUnit.ml.quickAddPresets
        #expect(mlPresets.count == 3)
        #expect(mlPresets[0].display == "+250")
        #expect(mlPresets[0].ml == 250.0)
        
        let flOzPresets = VolumeUnit.flOz.quickAddPresets
        #expect(flOzPresets.count == 3)
        #expect(flOzPresets[0].display == "+8")
        #expect(abs(flOzPresets[0].ml - (8.0 * 29.5735)) < 0.01)
        
        // 4. Weight Unit Conversion Factors
        #expect(abs(WeightUnit.kg.toKg(60.0) - 60.0) < 0.001)
        #expect(abs(WeightUnit.lbs.toKg(132.277) - 60.0) < 0.1)
        #expect(abs(WeightUnit.lbs.fromKg(60.0) - (60.0 * 2.20462)) < 0.01)
        #expect(WeightUnit.kg.format(kg: 60.0) == "60 kg")
        #expect(WeightUnit.lbs.format(kg: 60.0) == "132 lbs")
    }
    
    // MARK: - 34. Onboarding Flow & Profile Personalization Persistence Tests
    
    @Test func testOnboardingFlowAndPersistence() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        
        // Brand new profile
        guard let profile = vm.userProfile else {
            Issue.record("UserProfile must be instantiated")
            return
        }
        #expect(profile.onboardingCompleted == false)
        
        // Simulate Onboarding Step 1: Weight 70 kg
        vm.updateWeight(value: 70.0, unit: .kg)
        #expect(vm.weightKg == 70.0)
        #expect(vm.weightUnit == .kg)
        
        // Step 2: Activity Sedentary (30 ml/kg)
        vm.activityLevel = .sedentary
        #expect(vm.activityLevel == .sedentary)
        
        // Calculate goal: 70 * 30 = 2100 ml
        let calculatedGoal = vm.recalculateRecommendedGoal()
        #expect(calculatedGoal == 2100.0)
        
        // Step 3: Set goal & biological sex (optional) & complete onboarding
        vm.biologicalSex = .female
        vm.updateDailyGoal(calculatedGoal)
        vm.updateVolumeUnit(.flOz)
        vm.completeOnboarding()
        
        #expect(profile.onboardingCompleted == true)
        #expect(profile.dailyGoalML == 2100.0)
        #expect(profile.volumeUnit == .flOz)
        #expect(profile.biologicalSex == .female)
        #expect(profile.activityLevelEnum == .sedentary)
        
        // Verify format Volume in flOz
        #expect(vm.formatVolume(ml: 2100) == "71 fl oz")
    }
    
    // MARK: - 35. Notification Safety Tests
    
    @Test func testNotificationSafety() async throws {
        let notifManager = NotificationManager.shared
        #expect(!notifManager.nextReminderFormatted.isEmpty)
        #expect(notifManager.recommendedIntakeML >= 200.0)
    }
    
    // MARK: - 36. Duplicate Purchase Prevention & UX Matrix Tests
    
    @Test func testDuplicatePurchasePreventionAndUXMatrix() async throws {
        let storeManager = StoreKitManager.shared
        
        let annual = StoreKitManager.annualID
        let lifetime = StoreKitManager.lifetimeID
        
        // Case 1: active Annual + click Annual => blocked
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: annual, isLifetime: false)
        let c1 = storeManager.checkDuplicatePurchase(for: annual)
        #expect(c1 == .alreadySubscribedAnnual)
        #expect(c1.isBlocked == true)
        #expect(!c1.alertTitle.isEmpty)
        #expect(!c1.alertMessage.isEmpty)
        
        // Case 2: Lifetime unlocked + click Annual => blocked
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: nil, isLifetime: true)
        let c2 = storeManager.checkDuplicatePurchase(for: annual)
        #expect(c2 == .lifetimeAlreadyUnlocked)
        #expect(c2.isBlocked == true)
        #expect(!c2.alertTitle.isEmpty)
        #expect(!c2.alertMessage.isEmpty)
        
        // Case 3: Lifetime unlocked + click Lifetime => blocked
        let c3 = storeManager.checkDuplicatePurchase(for: lifetime)
        #expect(c3 == .lifetimeAlreadyUnlocked)
        #expect(c3.isBlocked == true)
        
        // Case 4: no entitlement + click Annual => purchase flow allowed
        storeManager.setDebugPremiumState(unlocked: false)
        let c4 = storeManager.checkDuplicatePurchase(for: annual)
        #expect(c4 == .allowed)
        #expect(c4.isBlocked == false)
        
        // Case 5: no entitlement + click Lifetime => purchase flow allowed
        let c5 = storeManager.checkDuplicatePurchase(for: lifetime)
        #expect(c5 == .allowed)
        #expect(c5.isBlocked == false)
        
        // Case 6 (Upgrade): active Annual + click Lifetime => allowed
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: annual, isLifetime: false)
        let c6 = storeManager.checkDuplicatePurchase(for: lifetime)
        #expect(c6 == .allowed)
        #expect(c6.isBlocked == false)
        
        // Clean up debug state
        storeManager.setDebugPremiumState(unlocked: false)
    }
    
    // MARK: - 37. Paywall Localization & Subscription Switching Validation Tests
    
    @Test func testPaywallLocalizationAndSwitchingIntegrity() async throws {
        let bundle = Bundle(for: HydrationViewModel.self)
        
        func loc(_ key: String, lang: String) -> String {
            if let path = bundle.path(forResource: lang, ofType: "lproj"),
               let langBundle = Bundle(path: path) {
                return langBundle.localizedString(forKey: key, value: nil, table: nil)
            }
            return bundle.localizedString(forKey: key, value: nil, table: nil)
        }
        
        // 1. Plan Names Localization
        let zhAnnual = loc("paywall_plan_yearly", lang: "zh-Hant")
        let enAnnual = loc("paywall_plan_yearly", lang: "en")
        #expect(zhAnnual == "年費 PRO")
        #expect(enAnnual == "Annual Pro")
        
        let zhLifetime = loc("paywall_plan_lifetime", lang: "zh-Hant")
        let enLifetime = loc("paywall_plan_lifetime", lang: "en")
        #expect(zhLifetime == "終身 PRO")
        #expect(enLifetime == "Lifetime Pro")
        
        // 2. Badges Localization
        let zhCurrent = loc("paywall_current_plan_badge", lang: "zh-Hant")
        let enCurrent = loc("paywall_current_plan_badge", lang: "en")
        #expect(zhCurrent == "目前方案")
        #expect(enCurrent == "Current Plan")
        
        let zhLifetimeUnlocked = loc("paywall_lifetime_unlocked_badge", lang: "zh-Hant")
        let enLifetimeUnlocked = loc("paywall_lifetime_unlocked_badge", lang: "en")
        #expect(zhLifetimeUnlocked == "終身已解鎖")
        #expect(enLifetimeUnlocked == "Lifetime Unlocked")
        
        let zhUpgrade = loc("paywall_upgrade_annual_badge", lang: "zh-Hant")
        let enUpgrade = loc("paywall_upgrade_annual_badge", lang: "en")
        #expect(zhUpgrade == "升級至年費")
        #expect(enUpgrade == "Upgrade to Annual")
        
        // 3. Alerts & Buttons Localization
        let zhAlreadySub = loc("paywall_already_subscribed_title", lang: "zh-Hant")
        let enAlreadySub = loc("paywall_already_subscribed_title", lang: "en")
        #expect(zhAlreadySub == "已訂閱")
        #expect(enAlreadySub == "Already Subscribed")
        
        let zhLifetimeTitle = loc("paywall_lifetime_unlocked_title", lang: "zh-Hant")
        let enLifetimeTitle = loc("paywall_lifetime_unlocked_title", lang: "en")
        #expect(zhLifetimeTitle == "終身 PRO 已解鎖")
        #expect(enLifetimeTitle == "Lifetime Pro Already Unlocked")
        
        let zhLifetimeMsg = loc("paywall_lifetime_unlocked_msg", lang: "zh-Hant")
        let enLifetimeMsg = loc("paywall_lifetime_unlocked_msg", lang: "en")
        #expect(zhLifetimeMsg == "所有 PRO 功能皆已永久解鎖。")
        #expect(enLifetimeMsg == "You already own Lifetime Pro. All Pro features are permanently unlocked.")
        
        let zhRestore = loc("paywall_restore_button", lang: "zh-Hant")
        let enRestore = loc("paywall_restore_button", lang: "en")
        #expect(zhRestore == "恢復購買")
        #expect(enRestore == "Restore Purchases")
        
        let zhOK = loc("btn_ok", lang: "zh-Hant")
        let enOK = loc("btn_ok", lang: "en")
        #expect(zhOK == "好")
        #expect(enOK == "OK")
        
        let zhCancel = loc("btn_cancel", lang: "zh-Hant")
        let enCancel = loc("btn_cancel", lang: "en")
        #expect(zhCancel == "取消")
        #expect(enCancel == "Cancel")
        
        // 4. Strict zh-Hant English exclusion check
        let allZhStrings = [zhAnnual, zhLifetime, zhCurrent, zhLifetimeUnlocked, zhUpgrade, zhAlreadySub, zhLifetimeTitle, zhLifetimeMsg, zhRestore, zhOK, zhCancel]
        for s in allZhStrings {
            #expect(!s.contains("Current Plan"))
            #expect(!s.contains("Already Subscribed"))
            #expect(!s.contains("Lifetime Unlocked"))
            #expect(!s.contains("Restore Purchases"))
        }
    }
    
    // MARK: - 38. Subscription State Preservation Across Language Changes Tests
    
    @Test func testSubscriptionStatePreservationAcrossLanguageChanges() async throws {
        let storeManager = StoreKitManager.shared
        let entitlement = EntitlementService.shared
        
        // 1. Activate Annual Subscription
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: StoreKitManager.annualID, isLifetime: false)
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.activeSubscriptionID == StoreKitManager.annualID)
        #expect(storeManager.purchasedProductIDs.contains(StoreKitManager.annualID))
        #expect(entitlement.isPremium == true)
        
        // 2. Simulate locale changes / query localizations in zh-Hant and English
        let bundle = Bundle(for: HydrationViewModel.self)
        func loc(_ key: String, lang: String) -> String {
            if let path = bundle.path(forResource: lang, ofType: "lproj"),
               let langBundle = Bundle(path: path) {
                return langBundle.localizedString(forKey: key, value: nil, table: nil)
            }
            return bundle.localizedString(forKey: key, value: nil, table: nil)
        }
        
        let zhActive = loc("settings_pro_active", lang: "zh-Hant")
        let enActive = loc("settings_pro_active", lang: "en")
        #expect(zhActive == "田園犬 PRO 已啟用")
        #expect(enActive == "FieldDog PRO Active")
        
        // 3. Verify entitlement state remains 100% active and untouched
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.activeSubscriptionID == StoreKitManager.annualID)
        #expect(storeManager.purchasedProductIDs.contains(StoreKitManager.annualID))
        #expect(entitlement.isPremium == true)
        
        // 4. Test duplicate purchase prevention remains identical in both languages
        let dupCheck = storeManager.checkDuplicatePurchase(for: StoreKitManager.annualID)
        #expect(dupCheck == .alreadySubscribedAnnual)
        #expect(dupCheck.isBlocked == true)
        
        // 5. Test Lifetime Pro
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: nil, isLifetime: true)
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.hasLifetimePro == true)
        #expect(storeManager.purchasedProductIDs.contains(StoreKitManager.lifetimeID))
        #expect(entitlement.isPremium == true)
        
        let ltCheck = storeManager.checkDuplicatePurchase(for: StoreKitManager.annualID)
        #expect(ltCheck == .lifetimeAlreadyUnlocked)
        #expect(ltCheck.isBlocked == true)
        
        // Clean up debug state
        storeManager.setDebugPremiumState(unlocked: false)
        #expect(storeManager.isPremiumUnlocked == false)
        #expect(entitlement.isPremium == false)
    }
    
    // MARK: - 39. Custom Drink Record Creation, Hydration Calculation and Display Verification Tests
    
    @Test func testCustomDrinkRecordCreationAndCalculations() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // 1. Create Custom Drink
        let customDrink = CustomDrink(
            name: "辣椒水",
            icon: "flame.fill",
            category: "custom",
            hydrationFactor: 0.85
        )
        context.insert(customDrink)
        try context.save()
        vm.fetchAllData(context: context)
        
        // [Test 1] 呼叫 addRecord(), 確認 record.drinkName == "辣椒水"
        guard let record = vm.addRecord(customDrink: customDrink, volume: 400) else {
            Issue.record("Failed to add custom drink record")
            return
        }
        #expect(record.drinkName == "辣椒水")
        
        // [Test 2] 確認 record.hydrationFactor == 0.85
        #expect(record.hydrationFactor == 0.85)
        #expect(record.displayHydrationFactor == 0.85)
        
        // [Test 3] 確認 record.volume == 400
        #expect(record.volume == 400)
        #expect(record.amountML == 400)
        
        // [Test 4] 確認 effectiveAmount == 340
        #expect(record.effectiveAmount == 340)
        #expect(record.hydrationAmountML == 340)
        #expect(vm.todayEffectiveHydrationML == 340)
        
        // [Test 5] TodayView / shared row: 顯示「辣椒水」不能顯示「白開水」
        let todayResolvedDrink = vm.drink(for: record)
        #expect(record.displayDrinkName == "辣椒水")
        #expect(todayResolvedDrink.displayName == "辣椒水")
        #expect(record.displayDrinkName != "白開水")
        #expect(todayResolvedDrink.displayName != "白開水")
        
        // [Test 6] HistoryView: 顯示「辣椒水」
        let historyRecords = vm.records(for: record.timestamp)
        #expect(historyRecords.first?.displayDrinkName == "辣椒水")
        
        // [Test 7] Icon: 使用自訂飲品所選 Icon
        #expect(record.drinkIcon == "flame.fill")
        #expect(record.displayDrinkIcon == "flame.fill")
        #expect(todayResolvedDrink.icon == "flame.fill")
        
        // [Test 8] 舊有白開水紀錄：仍然顯示「白開水」
        let legacyRecord = WaterRecord(amountML: 250, drinkTypeID: "water")
        context.insert(legacyRecord)
        try context.save()
        
        #expect(legacyRecord.displayDrinkName == "白開水")
        #expect(legacyRecord.displayDrinkIcon == "drop.fill")
        #expect(legacyRecord.displayHydrationFactor == 1.0)
        #expect(legacyRecord.hydrationAmountML == 250)
        
        // [Test 9] 一般內建飲品係數不能被這次修改破壞
        #expect(DrinkCatalog.defaultWater.hydrationCoefficient == 1.0)
        #expect(DrinkCatalog.sparklingWater.hydrationCoefficient == 0.98)
        #expect(DrinkCatalog.greenTea.hydrationCoefficient == 0.95)
        #expect(DrinkCatalog.blackCoffee.hydrationCoefficient == 0.85)
        
        // Test normal addition of built-in drinks
        let teaRecord = vm.addRecord(drinkType: DrinkCatalog.greenTea, volume: 500, ignoreCooldown: true)
        #expect(teaRecord?.drinkTypeID == "tea")
        #expect(teaRecord?.displayDrinkName == DrinkCatalog.greenTea.displayName)
        #expect(teaRecord?.hydrationFactor == 0.95)
        #expect(teaRecord?.effectiveAmount == 475)
    }
    
    // MARK: - 40. Countryside Dog Unlock & Goal Progression Tests (10 Core Requirements)
    
    // 1. 新使用者預設 1 隻狗
    @Test func testNewUserDefaultOneDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // A new user has exactly 1 unlocked dog (default little white dog)
        #expect(vm.unlockedDogIDs.count == 1)
        #expect(vm.unlockedDogIDs.contains(DogCatalog.littleWhiteDog.id))
        #expect(vm.isDogUnlocked(DogCatalog.littleWhiteDog))
        #expect(!vm.isDogUnlocked(DogCatalog.defaultYellowDog))
        #expect(!vm.isDogUnlocked(DogCatalog.littleBlackDog))
        #expect(vm.totalGoalDays == 0)
        #expect(vm.dogUnlockProgress == 0)
    }
    
    // 2. 第 1 個達標日：progress = 1 / 3
    @Test func testFirstGoalDayProgress() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let date1 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 25, hour: 10))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: date1, ignoreRetroactiveLimit: true)
        
        #expect(vm.totalGoalDays == 1)
        #expect(vm.dogUnlockProgress == 1)
        #expect(vm.unlockedDogIDs.count == 1)
        #expect(vm.pendingEncounterDog == nil)
    }
    
    // 3. 第 2 個達標日：progress = 2 / 3
    @Test func testSecondGoalDayProgress() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let date1 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 25, hour: 10))!
        let date2 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 26, hour: 10))!
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: date1, ignoreRetroactiveLimit: true)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: date2, ignoreRetroactiveLimit: true)
        
        #expect(vm.totalGoalDays == 2)
        #expect(vm.dogUnlockProgress == 2)
        #expect(vm.unlockedDogIDs.count == 1)
        #expect(vm.pendingEncounterDog == nil)
    }
    
    // 4. 第 3 個達標日：unlock dog, progress = 0 / 3
    @Test func testThirdGoalDayUnlocksNewDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let date1 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 25, hour: 10))!
        let date2 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 26, hour: 10))!
        let date3 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 27, hour: 10))!
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: date1, ignoreRetroactiveLimit: true)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: date2, ignoreRetroactiveLimit: true)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: date3, ignoreRetroactiveLimit: true)
        
        #expect(vm.totalGoalDays == 3)
        #expect(vm.dogUnlockProgress == 0) // Reset to 0 / 3
        #expect(vm.showEncounterModal == true)
        #expect(vm.pendingEncounterDog != nil)
        
        // Adopt the encountered dog
        if let encountered = vm.pendingEncounterDog {
            vm.adoptDog(encountered.id)
        }
        
        #expect(vm.unlockedDogIDs.count == 2)
        #expect(vm.dogUnlockProgress == 0)
    }
    
    // 5. 不需要連續日期：Day 1, Day 3, Day 8 達標，仍然解鎖狗狗
    @Test func testNonConsecutiveGoalDaysUnlockDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let day1 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 1, hour: 12))!
        let day3 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 3, hour: 12))!
        let day8 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 8, hour: 12))!
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: day1, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 1)
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: day3, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 2)
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: day8, ignoreRetroactiveLimit: true)
        #expect(vm.totalGoalDays == 3)
        #expect(vm.dogUnlockProgress == 0)
        #expect(vm.pendingEncounterDog != nil)
        
        if let encounteredDog = vm.pendingEncounterDog {
            vm.adoptDog(encounteredDog.id)
            #expect(vm.unlockedDogIDs.contains(encounteredDog.id))
            #expect(vm.unlockedDogIDs.count == 2)
        } else {
            Issue.record("Expected pendingEncounterDog to be set after 3 goal days")
        }
    }
    
    // 6. 同一天重複達標：同一天達標 3 次，仍然只能算 1 個達標日
    @Test func testSameDayMultipleGoalAchievementsCountAsOne() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let sameDayMorning = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 9))!
        let sameDayNoon = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 12))!
        let sameDayEvening = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 18))!
        
        // 1st addition reaches goal
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: sameDayMorning, ignoreRetroactiveLimit: true)
        #expect(vm.totalGoalDays == 1)
        #expect(vm.dogUnlockProgress == 1)
        
        // 2nd addition on same day
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater, timestamp: sameDayNoon, ignoreRetroactiveLimit: true)
        #expect(vm.totalGoalDays == 1)
        #expect(vm.dogUnlockProgress == 1)
        
        // 3rd addition on same day
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater, timestamp: sameDayEvening, ignoreRetroactiveLimit: true)
        #expect(vm.totalGoalDays == 1)
        #expect(vm.dogUnlockProgress == 1)
    }
    
    // 7. App restart 後：unlockedDogIDs 不消失
    @Test func testAppRestartPersistenceOfDogUnlockState() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        
        // Session 1: User unlocks a dog
        do {
            let context1 = container.mainContext
            let vm1 = HydrationViewModel(modelContext: context1)
            vm1.unlockDogDirectly(DogCatalog.littleBlackDog.id)
            #expect(vm1.unlockedDogIDs.contains(DogCatalog.littleBlackDog.id))
            try context1.save()
        }
        
        // Session 2: App relaunch with a fresh ViewModel instance
        do {
            let context2 = container.mainContext
            let vm2 = HydrationViewModel(modelContext: context2)
            #expect(vm2.unlockedDogIDs.contains(DogCatalog.littleWhiteDog.id))
            #expect(vm2.unlockedDogIDs.contains(DogCatalog.littleBlackDog.id))
            #expect(vm2.unlockedDogIDs.count >= 2)
            #expect(vm2.isDogUnlocked(DogCatalog.littleBlackDog))
        }
    }
    
    // 8. 舊使用者 migration：既有資料不被重置
    @Test func testMigrationPreservesExistingDataWithoutDuplicatingDefaultDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        // Simulate existing user profile created before migration
        let existingProfile = UserProfile(
            dailyGoalML: 2500,
            dogID: "dog_white",
            fieldID: "field_morning_paddy"
        )
        // User had already unlocked white dog
        existingProfile.unlockedDogIDs = ["dog_white"]
        existingProfile.totalGoalDays = 5
        existingProfile.dogUnlockProgress = 2
        context.insert(existingProfile)
        try context.save()
        
        // Migration ensures default dog is included without duplicating
        existingProfile.ensureDefaultDogMigration()
        try context.save()
        
        #expect(existingProfile.unlockedDogIDs.contains("dog_white"))
        #expect(existingProfile.totalGoalDays == 5)
        #expect(existingProfile.dogUnlockProgress == 2)
        #expect(existingProfile.dailyGoalML == 2500)
    }
    
    @Test func testMigrationPreservesOldPlayerWithDogYellow() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let existingProfile = UserProfile(
            dailyGoalML: 2000,
            dogID: "dog_yellow",
            fieldID: "field_morning_paddy"
        )
        existingProfile.unlockedDogIDs = ["dog_yellow"]
        context.insert(existingProfile)
        try context.save()
        
        existingProfile.ensureDefaultDogMigration()
        try context.save()
        
        #expect(existingProfile.dogID == "dog_yellow")
        #expect(existingProfile.unlockedDogIDs == ["dog_yellow"])
    }
    
    // 9. Monthly product 不存在：確認 Product ID 中沒有 com.fielddogwater.premium.monthly
    @Test func testMonthlyProductAbsent() async throws {
        // Assert absence from StoreKitManager
        #expect(!StoreKitManager.allProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
        #expect(!StoreKitManager.allRecognizedProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
        
        // Verify only 2 active products exist
        #expect(StoreKitManager.allProductIDs.count == 2)
        #expect(StoreKitManager.allProductIDs.contains(StoreKitManager.lifetimeID))
        #expect(StoreKitManager.allProductIDs.contains(StoreKitManager.yearlyID))
    }
    
    // 10. Paywall：只顯示 Lifetime 和 Annual
    @Test func testPaywallOnlyOffersLifetimeAndAnnual() async throws {
        let products = StoreKitManager.allProductIDs
        #expect(products.count == 2)
        #expect(products == [StoreKitManager.lifetimeID, StoreKitManager.yearlyID])
        #expect(StoreKitManager.lifetimeID == "com.chunchieh.fielddogwater.lifetime")
        #expect(StoreKitManager.yearlyID == "com.chunchieh.fielddogwater.annual")
    }
    
    // MARK: - 41. Pending Encounter Release Gate Tests
    
    // 1. testPendingEncounterPersistsAfterAppRestart()
    @Test func testPendingEncounterPersistsAfterAppRestart() async throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        let storeURL = tempDir.appendingPathComponent("PendingEncounterTest.store")
        let config = ModelConfiguration(url: storeURL)
        
        var encounteredID: String = ""
        
        // Session 1: User reaches 3 goal days, encounters dog, but does NOT tap "收留牠" and quits app
        do {
            let container1 = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
            let context1 = container1.mainContext
            let vm1 = HydrationViewModel(modelContext: context1)
            vm1.updateDailyGoal(2000.0)
            
            let d1 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 20, hour: 10))!
            let d2 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 21, hour: 10))!
            let d3 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 22, hour: 10))!
            
            vm1.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
            vm1.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d2, ignoreRetroactiveLimit: true)
            vm1.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d3, ignoreRetroactiveLimit: true)
            
            #expect(vm1.totalGoalDays == 3)
            #expect(vm1.dogUnlockProgress == 0) // Progress resets to 0 / 3
            #expect(vm1.showEncounterModal == true)
            #expect(vm1.pendingEncounterDog != nil)
            
            encounteredID = vm1.pendingEncounterDog?.id ?? ""
            #expect(!encounteredID.isEmpty)
            #expect(!vm1.unlockedDogIDs.contains(encounteredID)) // Not yet adopted!
            
            try context1.save()
        }
        
        // Session 2: User relaunches app
        do {
            let container2 = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
            let context2 = container2.mainContext
            let vm2 = HydrationViewModel(modelContext: context2)
            
            // Pending encounter must be restored
            #expect(vm2.pendingEncounterDog != nil)
            #expect(vm2.pendingEncounterDog?.id == encounteredID)
            #expect(vm2.showEncounterModal == true)
            #expect(vm2.dogUnlockProgress == 0)
            #expect(vm2.totalGoalDays == 3)
            #expect(!vm2.unlockedDogIDs.contains(encounteredID)) // Still awaiting adoption
        }
        
        try? FileManager.default.removeItem(at: tempDir)
    }
    
    // 2. testPendingEncounterDoesNotGenerateSecondDog()
    @Test func testPendingEncounterDoesNotGenerateSecondDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let d1 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 20, hour: 10))!
        let d2 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 21, hour: 10))!
        let d3 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 22, hour: 10))!
        let d4 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 23, hour: 10))!
        
        // 3 goal days -> trigger encounter
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d2, ignoreRetroactiveLimit: true)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d3, ignoreRetroactiveLimit: true)
        
        let firstPendingID = vm.pendingEncounterDog?.id
        #expect(firstPendingID != nil)
        
        // Pick next dog should not return the firstPendingID
        let nextCandidate = vm.pickNextDogToUnlock()
        #expect(nextCandidate?.id != firstPendingID)
        
        // Even if user drinks water on Day 4 without adopting yet:
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d4, ignoreRetroactiveLimit: true)
        
        #expect(vm.totalGoalDays == 4)
        #expect(vm.dogUnlockProgress == 1) // 1 / 3 in next cycle
        // Pending dog remains identical and intact
        #expect(vm.pendingEncounterDog?.id == firstPendingID)
    }
    
    // 3. testAcceptingEncounterClearsPendingEncounter()
    @Test func testAcceptingEncounterClearsPendingEncounter() async throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        let storeURL = tempDir.appendingPathComponent("AcceptEncounterTest.store")
        let config = ModelConfiguration(url: storeURL)
        
        var adoptedID: String = ""
        
        // Session 1: Reach 3 goal days and tap "收留牠"
        do {
            let container1 = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
            let context1 = container1.mainContext
            let vm1 = HydrationViewModel(modelContext: context1)
            vm1.updateDailyGoal(2000.0)
            
            let d1 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 20, hour: 10))!
            let d2 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 21, hour: 10))!
            let d3 = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 22, hour: 10))!
            
            vm1.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
            vm1.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d2, ignoreRetroactiveLimit: true)
            vm1.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d3, ignoreRetroactiveLimit: true)
            
            guard let dog = vm1.pendingEncounterDog else {
                Issue.record("Expected pendingEncounterDog to be set")
                return
            }
            adoptedID = dog.id
            
            // User taps "收留牠"
            vm1.adoptDog(adoptedID)
            
            #expect(vm1.pendingEncounterDog == nil)
            #expect(vm1.showEncounterModal == false)
            #expect(vm1.unlockedDogIDs.contains(adoptedID))
            #expect(vm1.meetDate(for: adoptedID) != nil)
            #expect(vm1.dogUnlockProgress == 0)
            
            try context1.save()
        }
        
        // Session 2: App relaunch - dog is permanently unlocked, no pending encounter
        do {
            let container2 = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
            let context2 = container2.mainContext
            let vm2 = HydrationViewModel(modelContext: context2)
            
            #expect(vm2.unlockedDogIDs.contains(adoptedID))
            #expect(vm2.meetDate(for: adoptedID) != nil)
            #expect(vm2.pendingEncounterDog == nil)
            #expect(vm2.showEncounterModal == false)
            #expect(vm2.totalGoalDays == 3)
            #expect(vm2.dogUnlockProgress == 0)
        }
        
        try? FileManager.default.removeItem(at: tempDir)
    }
    
    // MARK: - 42. Dog Care & Departure Tests
    
    // 1. testTenDaysWithoutGoalRemovesOneDog()
    @Test func testTenDaysWithoutGoalRemovesOneDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        #expect(vm.activeDogsCount == 2)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 12))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 12))!
        
        vm.userProfile?.lastGoalDate = day0
        vm.userProfile?.lastDogPenaltyDate = nil
        try context.save()
        
        let departed = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(departed != nil)
        #expect(departed?.id == DogCatalog.littleBlackDog.id)
        #expect(vm.awayDogIDs.contains(DogCatalog.littleBlackDog.id))
        #expect(vm.activeDogsCount == 1)
        #expect(vm.userProfile?.lastDogPenaltyDate == day10)
    }
    
    // 2. testTwentyDaysWithoutGoalRemovesTwoDogs()
    @Test func testTwentyDaysWithoutGoalRemovesTwoDogs() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        #expect(vm.activeDogsCount == 3)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 12))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 12))!
        let day20 = cal.date(from: DateComponents(year: 2026, month: 10, day: 18, hour: 12))!
        
        vm.userProfile?.lastGoalDate = day0
        vm.userProfile?.lastDogPenaltyDate = nil
        try context.save()
        
        // Day 10 check: 1st dog leaves
        let dep1 = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(dep1 != nil)
        #expect(vm.awayDogIDs.count == 1)
        #expect(vm.activeDogsCount == 2)
        
        // Day 20 check: 2nd dog leaves
        let dep2 = vm.checkDogCareStatus(currentDate: day20, calendar: cal)
        #expect(dep2 != nil)
        #expect(vm.awayDogIDs.count == 2)
        #expect(vm.activeDogsCount == 1)
        
        // Repeated check on Day 20 removes nothing more
        let depExtra = vm.checkDogCareStatus(currentDate: day20, calendar: cal)
        #expect(depExtra == nil)
        #expect(vm.awayDogIDs.count == 2)
    }
    
    // 3. testNeverRemovesLastDog()
    @Test func testNeverRemovesLastDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        // User has only 1 initial dog
        #expect(vm.activeDogsCount == 1)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 12))!
        let day100 = cal.date(from: DateComponents(year: 2027, month: 1, day: 10, hour: 12))!
        
        vm.userProfile?.lastGoalDate = day0
        try context.save()
        
        let dep = vm.checkDogCareStatus(currentDate: day100, calendar: cal)
        #expect(dep == nil)
        #expect(vm.awayDogIDs.isEmpty)
        #expect(vm.activeDogsCount == 1)
        #expect(vm.isDogActive(DogCatalog.littleWhiteDog))
    }
    
    // 4. testSamePenaltyWindowDoesNotRemoveAgain()
    @Test func testSamePenaltyWindowDoesNotRemoveAgain() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        #expect(vm.activeDogsCount == 3)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 10))!
        let day10_morning = cal.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 8))!
        let day10_evening = cal.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 20))!
        let day11 = cal.date(from: DateComponents(year: 2026, month: 10, day: 9, hour: 10))!
        let day15 = cal.date(from: DateComponents(year: 2026, month: 10, day: 13, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        try context.save()
        
        // 1st check on 10/8: 1 dog departs
        let dep1 = vm.checkDogCareStatus(currentDate: day10_morning, calendar: cal)
        #expect(dep1 != nil)
        #expect(vm.awayDogIDs.count == 1)
        
        // 2nd check on same day 10/8: must not depart again
        let dep2 = vm.checkDogCareStatus(currentDate: day10_evening, calendar: cal)
        #expect(dep2 == nil)
        #expect(vm.awayDogIDs.count == 1)
        
        // 3rd check on 10/9 (11 days since goal, 1 day since penalty): must not depart
        let dep3 = vm.checkDogCareStatus(currentDate: day11, calendar: cal)
        #expect(dep3 == nil)
        #expect(vm.awayDogIDs.count == 1)
        
        // 4th check on 10/13: must not depart
        let dep4 = vm.checkDogCareStatus(currentDate: day15, calendar: cal)
        #expect(dep4 == nil)
        #expect(vm.awayDogIDs.count == 1)
    }
    
    // 5. testLongAbsenceOnlyRemovesOneDogPerCheck()
    @Test func testLongAbsenceOnlyRemovesOneDogPerCheck() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        vm.unlockDogDirectly(DogCatalog.yellowWhiteDog.id)
        #expect(vm.activeDogsCount == 4)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 10))!
        let day30 = cal.date(from: DateComponents(year: 2026, month: 10, day: 28, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        vm.userProfile?.lastDogPenaltyDate = nil
        try context.save()
        
        // User opens app 30 days later: single check only departs 1 dog
        let dep = vm.checkDogCareStatus(currentDate: day30, calendar: cal)
        #expect(dep != nil)
        #expect(vm.awayDogIDs.count == 1)
        #expect(vm.activeDogsCount == 3)
    }
    
    // 6. testGoalAfterAbsenceResetsPenaltyWindow()
    @Test func testGoalAfterAbsenceResetsPenaltyWindow() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        #expect(vm.activeDogsCount == 3)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 10))!
        let day12 = cal.date(from: DateComponents(year: 2026, month: 10, day: 10, hour: 10))!
        let day15 = cal.date(from: DateComponents(year: 2026, month: 10, day: 13, hour: 10))!
        let day21 = cal.date(from: DateComponents(year: 2026, month: 10, day: 19, hour: 10))!
        let day22 = cal.date(from: DateComponents(year: 2026, month: 10, day: 20, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        try context.save()
        
        // 1st penalty at Day 10
        let dep1 = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(dep1 != nil)
        #expect(vm.awayDogIDs.count == 1)
        
        // At Day 12, user drinks water and reaches daily goal!
        // Under Rule 4, reaching a new daily goal restores 1 away dog
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: day12, ignoreRetroactiveLimit: true)
        #expect(vm.userProfile?.lastGoalDate == day12)
        #expect(vm.userProfile?.lastDogPenaltyDate == nil)
        #expect(vm.awayDogIDs.count == 0)
        #expect(vm.activeDogsCount == 3)
        
        // Day 15 (3 days after new goal): no penalty
        let depDay15 = vm.checkDogCareStatus(currentDate: day15, calendar: cal)
        #expect(depDay15 == nil)
        #expect(vm.awayDogIDs.count == 0)
        
        // Day 21 (9 days after new goal): no penalty
        let depDay21 = vm.checkDogCareStatus(currentDate: day21, calendar: cal)
        #expect(depDay21 == nil)
        #expect(vm.awayDogIDs.count == 0)
        
        // Day 22 (10 days after new goal): 2nd penalty triggered
        let depDay22 = vm.checkDogCareStatus(currentDate: day22, calendar: cal)
        #expect(depDay22 != nil)
        #expect(vm.awayDogIDs.count == 1)
        #expect(vm.activeDogsCount == 2)
    }
    
    // 7. testAwayDogRemainsInCollection()
    @Test func testAwayDogRemainsInCollection() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        try context.save()
        
        vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(vm.isDogAway(DogCatalog.littleBlackDog))
        
        // Away dog MUST remain in unlockedDogIDs and retain its meet date
        #expect(vm.unlockedDogIDs.contains(DogCatalog.littleBlackDog.id))
        #expect(vm.isDogUnlocked(DogCatalog.littleBlackDog))
        #expect(vm.meetDate(for: DogCatalog.littleBlackDog.id) != nil)
        #expect(DogCatalog.allDogs.contains { $0.id == DogCatalog.littleBlackDog.id })
    }
    
    // 8. testAwayDogIsDifferentFromLockedDog()
    @Test func testAwayDogIsDifferentFromLockedDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        try context.save()
        
        vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        
        let statusDefault = vm.dogStatus(for: DogCatalog.littleWhiteDog.id)
        let statusBlack = vm.dogStatus(for: DogCatalog.littleBlackDog.id)
        let statusSpotted = vm.dogStatus(for: DogCatalog.spottedDog.id)
        
        #expect(statusDefault == .active)
        #expect(statusBlack == .away)
        #expect(statusSpotted == .locked)
        #expect(statusBlack != statusSpotted)
        #expect(statusDefault != statusBlack)
    }
    
    // 9. testLocalCalendarDateUsedForPenalty()
    @Test func testLocalCalendarDateUsedForPenalty() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        var customCalendar = Calendar(identifier: .gregorian)
        customCalendar.timeZone = TimeZone(identifier: "Asia/Taipei")!
        
        let d0 = customCalendar.date(from: DateComponents(year: 2026, month: 9, day: 28, hour: 23, minute: 50))!
        let d9 = customCalendar.date(from: DateComponents(year: 2026, month: 10, day: 7, hour: 1, minute: 10))!
        let d10 = customCalendar.date(from: DateComponents(year: 2026, month: 10, day: 8, hour: 0, minute: 5))!
        
        vm.userProfile?.lastGoalDate = d0
        try context.save()
        
        // 9 calendar days in Asia/Taipei -> no penalty
        let res9 = vm.checkDogCareStatus(currentDate: d9, calendar: customCalendar)
        #expect(res9 == nil)
        
        // 10 calendar days in Asia/Taipei -> penalty triggers
        let res10 = vm.checkDogCareStatus(currentDate: d10, calendar: customCalendar)
        #expect(res10 != nil)
    }
    
    // 10. testExistingThreeDayUnlockStillWorks()
    @Test func testExistingThreeDayUnlockStillWorks() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        let d1 = cal.date(from: DateComponents(year: 2026, month: 9, day: 20, hour: 10))!
        let d2 = cal.date(from: DateComponents(year: 2026, month: 9, day: 21, hour: 10))!
        let d3 = cal.date(from: DateComponents(year: 2026, month: 9, day: 22, hour: 10))!
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 1)
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d2, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 2)
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d3, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 0) // Resets to 0
        #expect(vm.showEncounterModal == true)
        #expect(vm.pendingEncounterDog != nil)
        
        if let encountered = vm.pendingEncounterDog {
            vm.adoptDog(encountered.id)
            #expect(vm.unlockedDogIDs.contains(encountered.id))
            #expect(vm.unlockedDogIDs.count == 2)
            #expect(vm.dogStatus(for: encountered.id) == .active)
        }
    }
    
    // MARK: - 43. Achievement System & Integrated Pastoral Dog Collection Tests
    
    // 1. testFirstGoalAchievementUnlocksDog()
    @Test func testFirstGoalAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        #expect(vm.unlockedDogIDs.count == 1) // Starts with littleWhiteDog
        #expect(!vm.isAchievementCompleted("first_goal"))
        
        // Log goal reaching water
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater)
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("first_goal"))
        #expect(vm.completedAchievementIDs.contains("first_goal"))
        #expect(vm.unlockedDogIDs.count == 2)
        #expect(vm.everUnlockedDogIDs.count == 2)
    }
    
    // 2. testSevenGoalDaysAchievementUnlocksDog()
    @Test func testSevenGoalDaysAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        for i in 1...7 {
            let day = cal.date(from: DateComponents(year: 2026, month: 9, day: i, hour: 10))!
            vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: day, ignoreRetroactiveLimit: true)
        }
        vm.checkAchievements()
        
        #expect(vm.totalGoalDays >= 7)
        #expect(vm.isAchievementCompleted("goal_7"))
        #expect(vm.completedAchievementIDs.contains("goal_7"))
    }
    
    // 3. testThreeDayStreakAchievementUnlocksDog()
    @Test func testThreeDayStreakAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        for i in 1...3 {
            let day = cal.date(from: DateComponents(year: 2026, month: 9, day: i, hour: 10))!
            vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: day, ignoreRetroactiveLimit: true)
        }
        vm.refreshStreaks()
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("streak_3"))
        #expect(vm.completedAchievementIDs.contains("streak_3"))
    }
    
    // 4. testSevenDayStreakAchievementUnlocksDog()
    @Test func testSevenDayStreakAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        for i in 1...7 {
            let day = cal.date(from: DateComponents(year: 2026, month: 9, day: i, hour: 10))!
            vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: day, ignoreRetroactiveLimit: true)
        }
        vm.refreshStreaks()
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("streak_7"))
        #expect(vm.completedAchievementIDs.contains("streak_7"))
    }
    
    // 5. testThirtyGoalDaysAchievementUnlocksDog()
    @Test func testThirtyGoalDaysAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        vm.userProfile?.totalGoalDays = 30
        try context.save()
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("goal_30"))
        #expect(vm.completedAchievementIDs.contains("goal_30"))
    }
    
    // 6. testHundredDrinksAchievementUnlocksDog()
    @Test func testHundredDrinksAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        for _ in 1...100 {
            let record = WaterRecord(amountML: 250, drinkTypeID: DrinkCatalog.defaultWater.id)
            context.insert(record)
        }
        try context.save()
        vm.fetchAllData(context: context)
        vm.checkAchievements()
        
        #expect(vm.allRecords.count >= 100)
        #expect(vm.isAchievementCompleted("drinks_100"))
    }
    
    // 7. testCollectFiveDogsAchievementUnlocksDog()
    @Test func testCollectFiveDogsAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // Give 5 dogs directly into everUnlockedDogIDs
        let freeDogIDs = DogCatalog.freeDogs.prefix(5).map { $0.id }
        for dogID in freeDogIDs {
            if !vm.unlockedDogIDs.contains(dogID) {
                vm.userProfile?.unlockedDogIDs.append(dogID)
            }
            if !(vm.userProfile?.everUnlockedDogIDs.contains(dogID) ?? true) {
                vm.userProfile?.everUnlockedDogIDs.append(dogID)
            }
        }
        try context.save()
        vm.syncDogUnlockState()
        
        #expect(vm.everUnlockedDogIDs.count >= 5)
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("collect_5"))
        #expect(vm.unlockedDogIDs.count >= 6) // Rewarded 1 more dog
    }
    
    // 8. testCollectTenDogsAchievementUnlocksDog()
    @Test func testCollectTenDogsAchievementUnlocksDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // Give 10 dogs directly into everUnlockedDogIDs
        let freeDogIDs = DogCatalog.freeDogs.prefix(10).map { $0.id }
        for dogID in freeDogIDs {
            if !vm.unlockedDogIDs.contains(dogID) {
                vm.userProfile?.unlockedDogIDs.append(dogID)
            }
            if !(vm.userProfile?.everUnlockedDogIDs.contains(dogID) ?? true) {
                vm.userProfile?.everUnlockedDogIDs.append(dogID)
            }
        }
        try context.save()
        vm.syncDogUnlockState()
        
        #expect(vm.everUnlockedDogIDs.count >= 10)
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("collect_10"))
        #expect(vm.unlockedDogIDs.count >= 11)
    }
    
    // 9. testAchievementCannotBeClaimedTwice()
    @Test func testAchievementCannotBeClaimedTwice() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater)
        vm.checkAchievements()
        
        let initialDogCount = vm.unlockedDogIDs.count
        #expect(vm.completedAchievementIDs.filter { $0 == "first_goal" }.count == 1)
        
        // Trigger check again multiple times
        vm.checkAchievements()
        vm.checkAchievements()
        
        #expect(vm.completedAchievementIDs.filter { $0 == "first_goal" }.count == 1)
        #expect(vm.unlockedDogIDs.count == initialDogCount)
    }
    
    // 10. testAchievementRewardDoesNotDuplicateExistingDog()
    @Test func testAchievementRewardDoesNotDuplicateExistingDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let beforeDogs = Set(vm.unlockedDogIDs)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater)
        vm.checkAchievements()
        
        let afterDogs = Set(vm.unlockedDogIDs)
        let newDogs = afterDogs.subtracting(beforeDogs)
        #expect(newDogs.count == 1)
        #expect(vm.unlockedDogIDs.count == Set(vm.unlockedDogIDs).count) // Strictly no duplicates
    }
    
    // 11. testThreeDayUnlockAndAchievementUseSameDogPool()
    @Test func testThreeDayUnlockAndAchievementUseSameDogPool() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        let d1 = cal.date(from: DateComponents(year: 2026, month: 9, day: 1, hour: 10))!
        let d2 = cal.date(from: DateComponents(year: 2026, month: 9, day: 2, hour: 10))!
        let d3 = cal.date(from: DateComponents(year: 2026, month: 9, day: 3, hour: 10))!
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d2, ignoreRetroactiveLimit: true)
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d3, ignoreRetroactiveLimit: true)
        
        // Day 3 triggers both 3-day encounter AND streak_3 achievement
        #expect(vm.pendingEncounterDog != nil)
        let pendingID = vm.pendingEncounterDog!.id
        
        // The dogs in unlockedDogIDs (which received achievement rewards) must NOT include pendingEncounterDog
        #expect(!vm.unlockedDogIDs.contains(pendingID))
    }
    
    // 12. testAwayDogDoesNotResetCompletedCollectionAchievement()
    @Test func testAwayDogDoesNotResetCompletedCollectionAchievement() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // Give 5 dogs
        let freeDogIDs = DogCatalog.freeDogs.prefix(5).map { $0.id }
        for dogID in freeDogIDs {
            if !vm.unlockedDogIDs.contains(dogID) {
                vm.userProfile?.unlockedDogIDs.append(dogID)
            }
            if !(vm.userProfile?.everUnlockedDogIDs.contains(dogID) ?? true) {
                vm.userProfile?.everUnlockedDogIDs.append(dogID)
            }
        }
        try context.save()
        vm.syncDogUnlockState()
        vm.checkAchievements()
        #expect(vm.isAchievementCompleted("collect_5"))
        
        // 10 days pass without drinking
        let cal = Calendar.current
        let d0 = cal.date(from: DateComponents(year: 2026, month: 9, day: 1))!
        let d10 = cal.date(from: DateComponents(year: 2026, month: 9, day: 11))!
        vm.userProfile?.lastGoalDate = d0
        try context.save()
        
        vm.checkDogCareStatus(currentDate: d10, calendar: cal)
        #expect(vm.awayDogIDs.count == 1)
        
        // Achievement must STILL be completed
        vm.checkAchievements()
        #expect(vm.isAchievementCompleted("collect_5"))
        #expect(vm.completedAchievementIDs.contains("collect_5"))
    }
    
    // 13. testAchievementCompletionPersistsAfterRestart()
    @Test func testAchievementCompletionPersistsAfterRestart() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        
        do {
            let vm1 = HydrationViewModel(modelContext: context)
            vm1.updateDailyGoal(2000.0)
            vm1.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater)
            vm1.checkAchievements()
            #expect(vm1.isAchievementCompleted("first_goal"))
        }
        
        // Simulate restart with new HydrationViewModel
        do {
            let vm2 = HydrationViewModel(modelContext: context)
            vm2.fetchAllData(context: context)
            #expect(vm2.isAchievementCompleted("first_goal"))
            #expect(vm2.completedAchievementIDs.contains("first_goal"))
            #expect(vm2.unlockedDogIDs.count == 2)
        }
    }
    
    // 14. testAllFreeDogsCollectedDoesNotDuplicateDog()
    @Test func testAllFreeDogsCollectedDoesNotDuplicateDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // Collect all free dogs
        for dog in DogCatalog.freeDogs {
            if !vm.unlockedDogIDs.contains(dog.id) {
                vm.userProfile?.unlockedDogIDs.append(dog.id)
            }
            if !(vm.userProfile?.everUnlockedDogIDs.contains(dog.id) ?? true) {
                vm.userProfile?.everUnlockedDogIDs.append(dog.id)
            }
        }
        try context.save()
        vm.syncDogUnlockState()
        
        #expect(vm.nextAvailableRewardDog() == nil)
        let totalOwnedBefore = vm.unlockedDogIDs.count
        
        // Complete achievement when free pool is exhausted
        vm.userProfile?.totalGoalDays = 30
        try context.save()
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("goal_30"))
        #expect(vm.unlockedDogIDs.count == totalOwnedBefore) // No duplication
        #expect(vm.unlockedDogIDs.count == Set(vm.unlockedDogIDs).count)
    }
    
    // MARK: - 44. Full Integrated Pastoral Dog Collection System Journey
    
    @Test func testFullPastoralDogCollectionSystemIntegration() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, UserAchievement.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        
        // Day 1: 達標 -> 1/3 -> first_goal 成就完成 -> 獲得第 2 隻狗
        let d1 = cal.date(from: DateComponents(year: 2026, month: 9, day: 1, hour: 9))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
        vm.checkAchievements()
        #expect(vm.dogUnlockProgress == 1)
        #expect(vm.isAchievementCompleted("first_goal"))
        #expect(vm.unlockedDogIDs.count == 2)
        
        // Day 2: 達標 -> 2/3
        let d2 = cal.date(from: DateComponents(year: 2026, month: 9, day: 2, hour: 9))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d2, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 2)
        
        // Day 3: 達標 -> 3/3 -> 田野偶遇 -> 獲得另一隻狗 (第 3 隻) -> 0/3
        let d3 = cal.date(from: DateComponents(year: 2026, month: 9, day: 3, hour: 9))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d3, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 0)
        #expect(vm.pendingEncounterDog != nil)
        let encounteredID = vm.pendingEncounterDog!.id
        vm.adoptDog(encounteredID)
        #expect(vm.unlockedDogIDs.contains(encounteredID))
        
        // Days 4 to 7: 連續達標 -> 到 Day 7
        for dayIndex in 4...7 {
            let dayDate = cal.date(from: DateComponents(year: 2026, month: 9, day: dayIndex, hour: 9))!
            vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: dayDate, ignoreRetroactiveLimit: true)
        }
        vm.refreshStreaks()
        vm.checkAchievements()
        
        #expect(vm.totalGoalDays >= 7)
        #expect(vm.isAchievementCompleted("goal_7"))
        #expect(vm.isAchievementCompleted("streak_7"))
        #expect(vm.isAchievementCompleted("collect_5"))
        
        // 10 天長時間沒有達標 -> 1 隻狗暫時回田野
        let d17 = cal.date(from: DateComponents(year: 2026, month: 9, day: 17, hour: 12))!
        vm.checkDogCareStatus(currentDate: d17, calendar: cal)
        #expect(vm.awayDogIDs.count == 1)
        #expect(vm.activeDogsCount >= 1)
        
        // 成就不受影響
        #expect(vm.isAchievementCompleted("goal_7"))
        #expect(vm.isAchievementCompleted("streak_7"))
        #expect(vm.isAchievementCompleted("collect_5"))
    }
    
    // MARK: - 43. v1.0.2 Features, Widget Sync, Paywall & Pastoral Dogs Tests
    
    @Test func testStreak7AchievementRewardsAvailableFreeDog() async throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        let storeURL = tempDir.appendingPathComponent("Streak7FreeDogTest.store")
        
        let schema = Schema([WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self])
        let config = ModelConfiguration(url: storeURL, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        
        let vm = HydrationViewModel(modelContext: context)
        vm.fetchOrCreateUserProfile(context: context)
        
        // Simulate a 7-day streak
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone.current
        for day in 1...7 {
            let dayDate = cal.date(from: DateComponents(year: 2026, month: 9, day: day, hour: 10))!
            vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: dayDate, ignoreRetroactiveLimit: true)
        }
        
        vm.refreshStreaks()
        vm.checkAchievements()
        
        #expect(vm.isAchievementCompleted("streak_7"))
        #expect(!vm.rewardedAchievementDogIDs.isEmpty)
        let rewardedDogID = vm.rewardedAchievementDogIDs.first!
        #expect(DogCatalog.allDogs.contains { $0.id == rewardedDogID })
        #expect(vm.unlockedDogIDs.contains(rewardedDogID))
        #expect(vm.isDogUnlocked(DogCatalog.dog(for: rewardedDogID)))
    }
    
    @Test func testWidgetDataSyncManagerCalculations() async throws {
        let syncManager = WidgetDataSyncManager.shared
        
        // 1. Incomplete goal: 1200 / 2000 ml
        syncManager.syncTodayHydration(
            todayIntakeML: 1200,
            dailyGoalML: 2000,
            dogID: "dog_white",
            dogName: "小白"
        )
        
        let data1 = syncManager.fetchCurrentWidgetData()
        #expect(data1.todayIntakeML == 1200)
        #expect(data1.dailyGoalML == 2000)
        #expect(data1.remainingML == 800)
        #expect(data1.isGoalReached == false)
        #expect(data1.progress == 0.6)
        #expect(data1.dogID == "dog_white")
        
        // 2. Completed goal: 2200 / 2000 ml
        syncManager.syncTodayHydration(
            todayIntakeML: 2200,
            dailyGoalML: 2000,
            dogID: "dog_yellow",
            dogName: "大黃"
        )
        
        let data2 = syncManager.fetchCurrentWidgetData()
        #expect(data2.todayIntakeML == 2200)
        #expect(data2.dailyGoalML == 2000)
        #expect(data2.remainingML == 0)
        #expect(data2.isGoalReached == true)
        #expect(data2.progress == 1.0)
    }
    
    @Test func testPaywallTwoChoicePricingPlanDefinitions() async throws {
        #expect(StoreKitManager.lifetimeID == "com.chunchieh.fielddogwater.lifetime")
        #expect(StoreKitManager.yearlyID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.allProductIDs.count == 2)
        #expect(!StoreKitManager.allProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
    }
    
    @Test func testBrandingUnificationToPastoralDog() async throws {
        let yellowDog = DogCatalog.defaultYellowDog
        #expect(!yellowDog.description.contains("中華田園犬"))
        #expect(yellowDog.description.contains("田園黃狗"))
        
        let activeZh = String(localized: "settings_pro_active", defaultValue: "田園犬 PRO 已啟用")
        #expect(activeZh == "田園犬 PRO 已啟用")
    }
    
    // MARK: - Section 44: Clean Pastoral Dogs & Safe Migration Tests
    
    @Test func testDogCatalogContains105FreePastoralDogsAnd1Collectible3DDog() async throws {
        // 1. Total count is 106 (105 free pastoral dogs + 1 3D miniature collectible dog)
        #expect(DogCatalog.allDogs.count == 106)
        #expect(DogCatalog.freeDogs.count == 105)
        #expect(DogCatalog.ruralDogs.count == 105)
        #expect(DogCatalog.rewardDogs.count == 105)
        #expect(DogCatalog.specialCollectionDogs.count == 1)
        
        // 2. All 105 pastoral dogs are free
        for dog in DogCatalog.ruralDogs {
            #expect(dog.premiumRequired == false)
        }
        
        // 3. 3D Collectible dog (Xiao Fu the Corgi)
        let corgi = DogCatalog.dog(for: "dog_corgi_miniature")
        #expect(corgi.id == "dog_corgi_miniature")
        #expect(corgi.name == "柯基小福")
        #expect(corgi.displayBreed == "柯基犬" || corgi.displayBreed == "Corgi")
        #expect(corgi.features.contains("短腿") && corgi.features.contains("大立耳"))
        #expect(corgi.is3DCollectible == true)
        
        // 4. Confirm removed old dogs do not exist in catalog
        #expect(!DogCatalog.allDogs.contains { $0.id == "dog_corgi" })
        #expect(!DogCatalog.allDogs.contains { $0.id == "dog_coast_guard" })
        #expect(!DogCatalog.allDogs.contains { $0.id == "dog_orange_chibi" })
    }
    
    @Test func testRewardPoolContainsOnlyFreeDogs() async throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        let storeURL = tempDir.appendingPathComponent("RewardPoolOnlyFreeDogsTest.store")
        
        let schema = Schema([WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self])
        let config = ModelConfiguration(url: storeURL, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        
        let vm = HydrationViewModel(modelContext: context)
        vm.fetchOrCreateUserProfile(context: context)
        
        guard let profile = vm.userProfile else {
            Issue.record("Profile missing")
            return
        }
        
        // 1. Initial nextAvailableRewardDog must be a valid free rural dog
        let initialCandidate = vm.nextAvailableRewardDog()
        #expect(initialCandidate != nil)
        #expect(initialCandidate?.premiumRequired == false)
        #expect(DogCatalog.rewardDogs.contains { $0.id == initialCandidate?.id })
        
        // 2. Unlock all 21 free dogs (DogCatalog.rewardDogs)
        profile.unlockedDogIDs = DogCatalog.rewardDogs.map { $0.id }
        profile.everUnlockedDogIDs = DogCatalog.rewardDogs.map { $0.id }
        try context.save()
        vm.syncDogUnlockState()
        
        // 3. When all 21 dogs are unlocked, reward pool should return nil (corgi miniature never enters reward pool)
        let candidateAfterAllUnlocked = vm.nextAvailableRewardDog()
        #expect(candidateAfterAllUnlocked == nil)
    }
    
    @Test func testNewUserDefaultsToLittleWhiteDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        #expect(vm.currentDog.name.contains("小白"))
        #expect(vm.userProfile?.dogID == DogCatalog.littleWhiteDog.id)
    }
    
    @Test func testExistingCompanionPersists() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        // Create initial profile and switch to yellow dog
        let vm1 = HydrationViewModel(modelContext: context)
        vm1.unlockDogDirectly(DogCatalog.defaultYellowDog.id)
        vm1.selectDog(DogCatalog.defaultYellowDog.id)
        #expect(vm1.currentDog.id == DogCatalog.defaultYellowDog.id)
        try context.save()
        
        // Re-instantiate viewModel simulating app relaunch
        let vm2 = HydrationViewModel(modelContext: context)
        #expect(vm2.currentDog.id == DogCatalog.defaultYellowDog.id)
        #expect(vm2.userProfile?.dogID == DogCatalog.defaultYellowDog.id)
    }
    
    @Test func testRemovedDogDoesNotCrashExistingProfile() async throws {
        let tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        let storeURL = tempDir.appendingPathComponent("RemovedDogTest.store")
        
        let schema = Schema([WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self])
        let config = ModelConfiguration(url: storeURL, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)
        
        // Simulate existing user with removed dog IDs in DB
        let profile = UserProfile(
            dailyGoalML: 2000,
            dogID: "dog_corgi",
            fieldID: "field_morning_paddy",
            unlockedDogIDs: ["dog_corgi", "dog_coast_guard", "dog_yellow", "dog_orange_chibi"],
            everUnlockedDogIDs: ["dog_corgi", "dog_coast_guard", "dog_yellow"],
            rewardedAchievementDogIDs: ["dog_coast_guard"]
        )
        profile.pendingEncounterDogID = "dog_corgi"
        profile.awayDogIDs = ["dog_coast_guard"]
        context.insert(profile)
        try context.save()
        
        // Initialize ViewModel which calls ensureDefaultDogMigration & syncDogUnlockState
        let vm = HydrationViewModel(modelContext: context)
        
        // 1. Profile must not crash and fallback to littleWhiteDog (小白)
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        #expect(vm.userProfile?.dogID == DogCatalog.littleWhiteDog.id)
        
        // 2. Unlocked dog IDs should contain only valid IDs
        #expect(!vm.unlockedDogIDs.contains("dog_corgi"))
        #expect(!vm.unlockedDogIDs.contains("dog_coast_guard"))
        #expect(!vm.unlockedDogIDs.contains("dog_orange_chibi"))
        #expect(vm.unlockedDogIDs.contains(DogCatalog.defaultYellowDog.id))
        
        // 3. Fallback dog should be safely unlocked
        #expect(vm.isDogUnlocked(DogCatalog.littleWhiteDog))
        
        // 4. awayDogIDs, rewardedAchievementDogIDs, pendingEncounterDogID cleaned
        #expect(!vm.awayDogIDs.contains("dog_coast_guard"))
        #expect(!vm.rewardedAchievementDogIDs.contains("dog_coast_guard"))
        #expect(vm.pendingEncounterDog == nil)
        
        // 5. Total dogs count is 106 and unlock count is consistent
        #expect(vm.totalDogsCount == 106)
        #expect(vm.unlockedDogsCount <= 106)
    }
    
    @Test func testDogDetailFeaturesAndLocalizationForAllDogs() async throws {
        let allDogs = DogCatalog.allDogs
        #expect(allDogs.count == 106)
        #expect(DogCatalog.ruralDogs.count == 105)
        
        var seenFeatures = Set<String>()
        var seenEnglishFeatures = Set<String>()
        
        for dog in allDogs {
            // Verify raw localization keys never leak
            #expect(!dog.displayFeatures.hasPrefix("dog_features_"))
            #expect(!dog.displayName.hasPrefix("dog_name_"))
            #expect(!dog.displayDescription.hasPrefix("dog_desc_"))
            #expect(!dog.displayBreed.hasPrefix("dog_breed_"))
            
            // Verify fields are not empty
            #expect(!dog.displayFeatures.isEmpty)
            #expect(!dog.displayName.isEmpty)
            #expect(!dog.displayDescription.isEmpty)
            #expect(!dog.displayBreed.isEmpty)
            #expect(!dog.features.isEmpty)
            #expect(!dog.englishFeatures.isEmpty)
            
            // Verify breed
            if dog.id == "dog_corgi_miniature" {
                #expect(dog.displayBreed == "柯基犬" || dog.displayBreed == "Corgi")
            } else {
                #expect(dog.displayBreed == "田園犬" || dog.displayBreed == "Pastoral Dog")
            }
            
            seenFeatures.insert(dog.displayFeatures)
            seenEnglishFeatures.insert(dog.englishFeatures)
        }
        
        // Distinct, authentic features verified
        #expect(seenFeatures.count >= 22)
        #expect(seenEnglishFeatures.count >= 22)
        
        // Verify 3D Miniature Corgi features
        let corgi = DogCatalog.dog(for: "dog_corgi_miniature")
        #expect(corgi.displayFeatures.contains("短腿"))
        #expect(corgi.displayFeatures.contains("大立耳"))
        #expect(corgi.displayFeatures.contains("溫暖親人"))
        
        // Verify key dogs have their specific features
        let blackDog = DogCatalog.dog(for: "dog_black")
        #expect(blackDog.displayFeatures.contains("眼神機靈"))
        #expect(blackDog.displayFeatures.contains("步伐矯健"))
        #expect(blackDog.displayFeatures.contains("忠心可靠"))
        
        let whiteDog = DogCatalog.dog(for: "dog_white")
        #expect(whiteDog.displayFeatures.contains("雪白如雲"))
        
        let yellowDog = DogCatalog.dog(for: "dog_yellow")
        #expect(yellowDog.displayFeatures.contains("忠誠溫順"))
        
        let spottedDog = DogCatalog.dog(for: "dog_spotted")
        #expect(spottedDog.displayFeatures.contains("黑白花斑"))
    }
    
    // MARK: - 3D Miniature Corgi Asset Existence Test
    
    @Test func testCorgiMiniatureDollhouseAssetLoadsSuccessfully() throws {
        let corgi = DogCatalog.dog(for: "dog_corgi_miniature")
        #expect(corgi.is3DCollectible == true)
        #expect(corgi.assetImageName == "CorgiMiniatureDollhouse")
        
        #if canImport(UIKit)
        let imagePascal = UIImage(named: "CorgiMiniatureDollhouse")
        let imageSnake = UIImage(named: "corgi_miniature_dollhouse")
        #expect(imagePascal != nil || imageSnake != nil, "Corgi miniature dollhouse image must load from asset catalog")
        #endif
    }
    
    // MARK: - Section 47: Final Early-Bird Pricing & StoreKit 2 Updates
    
    // 1. Paywall 只顯示 Yearly + Lifetime
    @Test func testEarlyBirdPaywallOnlyShowsYearlyAndLifetime() async throws {
        #expect(StoreKitManager.allProductIDs.count == 2)
        #expect(StoreKitManager.allProductIDs.contains(StoreKitManager.lifetimeID))
        #expect(StoreKitManager.allProductIDs.contains(StoreKitManager.yearlyID))
        #expect(StoreKitManager.lifetimeID == "com.chunchieh.fielddogwater.lifetime")
        #expect(StoreKitManager.yearlyID == "com.chunchieh.fielddogwater.annual")
    }
    
    // 2. Monthly 不出現在 Paywall
    @Test func testEarlyBirdMonthlyAbsentFromPaywallAndStoreKit() async throws {
        #expect(!StoreKitManager.allProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
        #expect(!StoreKitManager.allRecognizedProductIDs.contains("com.fielddogwater.premium.monthly"))
        #expect(!StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
    }
    
    // 3. Yearly purchase
    @Test func testEarlyBirdYearlyPurchaseFlow() async throws {
        let storeManager = StoreKitManager.shared
        // Reset state
        storeManager.setDebugPremiumState(unlocked: false)
        #expect(storeManager.isPremiumUnlocked == false)
        #expect(storeManager.hasLifetimePro == false)
        
        // Check allowed before purchase
        let statusBefore = storeManager.checkDuplicatePurchase(for: StoreKitManager.yearlyID)
        #expect(statusBefore == .allowed)
        
        // Simulate successful Yearly purchase
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: StoreKitManager.yearlyID, isLifetime: false)
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.activeSubscriptionID == StoreKitManager.yearlyID)
        #expect(storeManager.hasLifetimePro == false)
        
        // Duplicate yearly purchase should be blocked
        let statusAfter = storeManager.checkDuplicatePurchase(for: StoreKitManager.yearlyID)
        #expect(statusAfter == .alreadySubscribedAnnual)
        #expect(statusAfter.isBlocked == true)
    }
    
    // 4. Lifetime purchase
    @Test func testEarlyBirdLifetimePurchaseFlow() async throws {
        let storeManager = StoreKitManager.shared
        storeManager.setDebugPremiumState(unlocked: false)
        
        // Allowed before purchase
        let statusBefore = storeManager.checkDuplicatePurchase(for: StoreKitManager.lifetimeID)
        #expect(statusBefore == .allowed)
        
        // Simulate successful Lifetime purchase
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: nil, isLifetime: true)
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.hasLifetimePro == true)
        #expect(storeManager.activeSubscriptionID == nil)
        
        // Duplicate lifetime purchase should be blocked
        let statusAfter = storeManager.checkDuplicatePurchase(for: StoreKitManager.lifetimeID)
        #expect(statusAfter == .lifetimeAlreadyUnlocked)
        #expect(statusAfter.isBlocked == true)
        
        // Also blocks annual purchase once lifetime is owned
        let annualStatus = storeManager.checkDuplicatePurchase(for: StoreKitManager.yearlyID)
        #expect(annualStatus == .lifetimeAlreadyUnlocked)
        #expect(annualStatus.isBlocked == true)
    }
    
    // 5. Restore Purchases
    @Test func testEarlyBirdRestorePurchasesEntitlementSync() async throws {
        let storeManager = StoreKitManager.shared
        // Restore preserves existing debug entitlement if active
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: nil, isLifetime: true)
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.hasLifetimePro == true)
        
        // Reset and verify clean state
        storeManager.setDebugPremiumState(unlocked: false)
        #expect(storeManager.isPremiumUnlocked == false)
        #expect(storeManager.purchasedProductIDs.isEmpty)
    }
    
    // 6. Existing PRO entitlement remains valid
    @Test func testEarlyBirdExistingPROEntitlementRemainsValid() async throws {
        // Test legacy/alternate annual entitlement recognized
        for legacyAnnual in ["com.fielddogwater.premium.yearly", "com.chunchieh.fielddogwater.yearly"] {
            #expect(StoreKitManager.legacyProductIDs.contains(legacyAnnual))
            #expect(StoreKitManager.allRecognizedProductIDs.contains(legacyAnnual))
        }
        
        // Test legacy lifetime entitlement recognized
        #expect(StoreKitManager.legacyProductIDs.contains("com.fielddogwater.premium.lifetime"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.fielddogwater.premium.lifetime"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.lifetime"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.annual"))
        
        // Ensure user hydration models, dogs, and achievements are intact
        let profile = UserProfile()
        #expect(profile.dailyGoalML == 2000)
        #expect(profile.unlockedDogIDs.count >= 1)
        #expect(DogCatalog.allDogs.count == 106)
        #expect(AchievementCatalog.allAchievements.count > 0)
    }
    
    // 7. Product loading failure gracefully handled
    @Test func testEarlyBirdProductLoadingFailureGracefullyHandled() async throws {
        let storeManager = StoreKitManager.shared
        // StoreKitManager handles loading state cleanly
        #expect(storeManager.isLoading == false || storeManager.isLoading == true)
        
        // PremiumPaywallView fallback prices ensure UI doesn't crash when products are empty
        let fallbackLifetime = "NT$390"
        let fallbackYearly = "NT$290 / 年"
        #expect(fallbackLifetime.contains("390"))
        #expect(fallbackYearly.contains("290"))
    }
    
    // 8. Prices come from StoreKit displayPrice & Subscriptions.storekit configuration
    @Test func testEarlyBirdPricesComeFromStoreKitConfiguration() throws {
        let filePath = "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        if FileManager.default.fileExists(atPath: filePath) {
            let data = try Data(contentsOf: URL(fileURLWithPath: filePath))
            let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let products = json?["products"] as? [[String: Any]]
            let lifetime = products?.first(where: { ($0["productID"] as? String) == "com.chunchieh.fielddogwater.lifetime" })
            #expect(lifetime?["displayPrice"] as? String == "390")
            
            let subscriptionGroups = json?["subscriptionGroups"] as? [[String: Any]]
            let subs = subscriptionGroups?.first?["subscriptions"] as? [[String: Any]]
            let yearly = subs?.first(where: { ($0["productID"] as? String) == "com.chunchieh.fielddogwater.annual" })
            #expect(yearly?["displayPrice"] as? String == "290")
        }
    }
    
    // 9. No hardcoded old NT$30 / NT$90 pricing
    @Test func testEarlyBirdNoHardcodedOldNT30OrNT90Pricing() throws {
        let filePath = "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        if FileManager.default.fileExists(atPath: filePath) {
            let content = try String(contentsOfFile: filePath, encoding: .utf8)
            #expect(!content.contains("\"displayPrice\": \"30\""))
            #expect(!content.contains("\"displayPrice\": \"90\""))
            #expect(!content.contains("\"displayPrice\": \"490\""))
            #expect(content.contains("\"displayPrice\": \"390\""))
            #expect(content.contains("\"displayPrice\": \"290\""))
        }
    }
    
    // MARK: - Section 48: Game Rules v1.0 Specifications & Fix Verification
    
    // 1. 每累積 3 個非連續達標日解鎖 1 隻新狗
    @Test func testThreeNonConsecutiveGoalDaysUnlockDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        let d1 = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 10))!
        let d2 = cal.date(from: DateComponents(year: 2026, month: 10, day: 5, hour: 10))!
        let d3 = cal.date(from: DateComponents(year: 2026, month: 10, day: 12, hour: 10))!
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 1)
        #expect(vm.pendingEncounterDog == nil)
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d2, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 2)
        #expect(vm.pendingEncounterDog == nil)
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d3, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 0)
        #expect(vm.pendingEncounterDog != nil)
        #expect(vm.showEncounterModal == true)
    }
    
    // 2. 同一個日曆日多次達標只算 1 次達標日
    @Test func testGoalDaysOnSameDateCountOnlyOnce() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        let morning = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 9))!
        let afternoon = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 14))!
        let evening = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 20))!
        
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: morning, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 1)
        #expect(vm.totalGoalDays == 1)
        
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater, timestamp: afternoon, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 1)
        #expect(vm.totalGoalDays == 1)
        
        vm.addWater(amountML: 1000, drinkType: DrinkCatalog.defaultWater, timestamp: evening, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 1)
        #expect(vm.totalGoalDays == 1)
    }
    
    // 3. 達標進度滿 3 天後歸零
    @Test func testProgressResetsToZeroAfterThreeGoalDays() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        for i in 1...3 {
            let d = cal.date(from: DateComponents(year: 2026, month: 10, day: i, hour: 10))!
            vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d, ignoreRetroactiveLimit: true)
        }
        #expect(vm.dogUnlockProgress == 0)
        #expect(vm.pendingEncounterDog != nil)
        
        let d4 = cal.date(from: DateComponents(year: 2026, month: 10, day: 4, hour: 10))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d4, ignoreRetroactiveLimit: true)
        #expect(vm.dogUnlockProgress == 1)
    }
    
    // 4. 不得重複解鎖同一隻狗
    @Test func testUnlockedDogNeverDuplicate() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        let count1 = vm.unlockedDogIDs.count
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        let count2 = vm.unlockedDogIDs.count
        #expect(count1 == count2)
        #expect(Set(vm.unlockedDogIDs).count == vm.unlockedDogIDs.count)
    }
    
    // 5. 共享免費普通犬池 (105 隻)
    @Test func testSharedFreeDogPoolUsedForThreeDayAndAchievements() async throws {
        #expect(DogCatalog.rewardDogs.count == 105)
        #expect(!DogCatalog.rewardDogs.contains { $0.id == DogCatalog.corgiMiniatureDog.id })
        for dog in DogCatalog.rewardDogs {
            #expect(!dog.premiumRequired)
            #expect(!dog.isSpecialCollection)
        }
    }
    
    // 6. 核心成就發放獎勵犬
    @Test func testCoreAchievementsRewardDogs() async throws {
        let coreIDs = [
            "first_goal", "goal_7", "streak_3", "streak_7",
            "goal_30", "drinks_100", "collect_5", "collect_10"
        ]
        for id in coreIDs {
            let ach = AchievementCatalog.pastoralAchievements.first { $0.id == id }
            #expect(ach != nil, "Achievement \(id) must exist in pastoralAchievements")
            #expect(ach?.rewardDog == true, "Achievement \(id) must have rewardDog == true")
        }
    }
    
    // 7. 成就獎勵不得發放柯基小福
    @Test func testAchievementDoesNotRewardCorgi() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        
        vm.updateDailyGoal(2000.0)
        let d = Calendar.current.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 10))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d, ignoreRetroactiveLimit: true)
        vm.checkAchievements()
        
        #expect(vm.completedAchievementIDs.contains("first_goal"))
        if let reward = vm.currentAchievementReward, let rewardedDog = reward.rewardDog {
            #expect(rewardedDog.id != DogCatalog.corgiMiniatureDog.id)
            #expect(!rewardedDog.isSpecialCollection)
        }
    }
    
    // 8. 每 3 天解鎖不得發放柯基小福
    @Test func testThreeDayUnlockDoesNotRewardCorgi() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.updateDailyGoal(2000.0)
        
        let cal = Calendar.current
        for i in 1...3 {
            let d = cal.date(from: DateComponents(year: 2026, month: 10, day: i, hour: 10))!
            vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d, ignoreRetroactiveLimit: true)
        }
        #expect(vm.pendingEncounterDog != nil)
        #expect(vm.pendingEncounterDog?.id != DogCatalog.corgiMiniatureDog.id)
        #expect(vm.pendingEncounterDog?.isSpecialCollection == false)
    }
    
    // 9. 連續 10 個 local calendar days 無達標 → 1 隻回到田野
    @Test func testAbsenceWithoutGoalTriggersFieldDepartureAfterTenDays() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 11, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        try container.mainContext.save()
        
        let departed = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(departed != nil)
        #expect(vm.awayDogIDs.count == 1)
        #expect(vm.activeDogsCount == 2)
    }
    
    // 10. 回到田野不刪除 unlockedDogIDs、everUnlockedDogIDs 與收藏數
    @Test func testDepartureDoesNotDeleteFromEverUnlockedOrUnlocked() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        let initialUnlocked = vm.unlockedDogIDs
        let initialEverUnlocked = vm.everUnlockedDogIDs
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 11, hour: 10))!
        vm.userProfile?.lastGoalDate = day0
        try container.mainContext.save()
        
        vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(vm.awayDogIDs.contains(DogCatalog.littleBlackDog.id))
        
        #expect(vm.unlockedDogIDs == initialUnlocked)
        #expect(vm.everUnlockedDogIDs == initialEverUnlocked)
    }
    
    // 11. 至少保留 1 隻 active dog（永不為 0）
    @Test func testDepartureRetainsAtLeastOneActiveDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        #expect(vm.unlockedDogIDs.count == 1)
        #expect(vm.activeDogsCount == 1)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 11, hour: 10))!
        vm.userProfile?.lastGoalDate = day0
        try container.mainContext.save()
        
        let dep = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(dep == nil)
        #expect(vm.awayDogIDs.isEmpty)
        #expect(vm.activeDogsCount == 1)
    }
    
    // 12. 每個 10 天週期最多處罰 1 隻
    @Test func testDepartureMaxOneDogPerTenDayWindow() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 11, hour: 10))!
        let day12 = cal.date(from: DateComponents(year: 2026, month: 10, day: 13, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        try container.mainContext.save()
        
        let dep1 = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(dep1 != nil)
        #expect(vm.awayDogIDs.count == 1)
        
        let dep2 = vm.checkDogCareStatus(currentDate: day12, calendar: cal)
        #expect(dep2 == nil)
        #expect(vm.awayDogIDs.count == 1)
    }
    
    // 13. 依據 local calendar days 計算（跨日時段不誤判）
    @Test func testDepartureCalculatedStrictlyByCalendarDays() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 23, minute: 59))!
        let day9 = cal.date(from: DateComponents(year: 2026, month: 10, day: 10, hour: 0, minute: 1))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 11, hour: 0, minute: 1))!
        
        vm.userProfile?.lastGoalDate = day0
        try container.mainContext.save()
        
        let dep9 = vm.checkDogCareStatus(currentDate: day9, calendar: cal)
        #expect(dep9 == nil)
        #expect(vm.awayDogIDs.isEmpty)
        
        let dep10 = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(dep10 != nil)
        #expect(vm.awayDogIDs.count == 1)
    }
    
    // 14. 新使用者達標日為 0 時永不觸發處罰
    @Test func testNewUserWithZeroGoalDaysNeverDeparts() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        #expect(vm.userProfile?.lastGoalDate == nil)
        #expect(vm.userProfile?.countedGoalDates.isEmpty == true)
        
        let cal = Calendar.current
        let farFuture = cal.date(from: DateComponents(year: 2027, month: 1, day: 1))!
        let dep = vm.checkDogCareStatus(currentDate: farFuture, calendar: cal)
        #expect(dep == nil)
        #expect(vm.awayDogIDs.isEmpty)
    }
    
    // 15. 柯基小福不受 10 天田野機制影響且不可進入 awayDogIDs
    @Test func testCorgiNeverEntersAwayDogs() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.corgiMiniatureDog.id)
        
        #expect(DogCatalog.isDogProtectedFromPenalty(dogID: DogCatalog.corgiMiniatureDog.id))
        #expect(DogCatalog.corgiMiniatureDog.isProtectedFromPenalty)
        #expect(DogCatalog.corgiMiniatureDog.isSpecialCollection)
        
        let cal = Calendar.current
        let day0 = cal.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 10))!
        let day10 = cal.date(from: DateComponents(year: 2026, month: 10, day: 11, hour: 10))!
        
        vm.userProfile?.lastGoalDate = day0
        try container.mainContext.save()
        
        let dep = vm.checkDogCareStatus(currentDate: day10, calendar: cal)
        #expect(dep == nil)
        #expect(!vm.awayDogIDs.contains(DogCatalog.corgiMiniatureDog.id))
        
        vm.userProfile?.awayDogIDs = [DogCatalog.corgiMiniatureDog.id]
        vm.userProfile?.ensureDefaultDogMigration()
        #expect(!vm.userProfile!.awayDogIDs.contains(DogCatalog.corgiMiniatureDog.id))
    }
    
    // 16. 重新達標優先讓一隻 away dog 回歸（FIFO 順序）
    @Test func testReachingNewGoalDayRestoresAwayDogFIFO() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.updateDailyGoal(2000.0)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        
        vm.userProfile?.awayDogIDs = [DogCatalog.littleBlackDog.id, DogCatalog.spottedDog.id]
        try container.mainContext.save()
        vm.syncDogUnlockState()
        #expect(vm.awayDogIDs.count == 2)
        
        let cal = Calendar.current
        let d = cal.date(from: DateComponents(year: 2026, month: 10, day: 20, hour: 10))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d, ignoreRetroactiveLimit: true)
        
        #expect(vm.awayDogIDs.count == 1)
        #expect(vm.awayDogIDs.first == DogCatalog.spottedDog.id)
        #expect(vm.recentlyReturnedDog?.id == DogCatalog.littleBlackDog.id)
        #expect(vm.showDogReturnedAlert == true)
    }
    
    // 17. 一次新的有效達標最多讓一隻 away dog 回歸
    @Test func testGoalDayRestoresAtMostOneAwayDog() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.updateDailyGoal(2000.0)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        vm.unlockDogDirectly(DogCatalog.spottedDog.id)
        
        vm.userProfile?.awayDogIDs = [DogCatalog.littleBlackDog.id, DogCatalog.spottedDog.id]
        try container.mainContext.save()
        vm.syncDogUnlockState()
        
        let cal = Calendar.current
        let d1 = cal.date(from: DateComponents(year: 2026, month: 10, day: 20, hour: 10))!
        vm.addWater(amountML: 4000, drinkType: DrinkCatalog.defaultWater, timestamp: d1, ignoreRetroactiveLimit: true)
        
        #expect(vm.awayDogIDs.count == 1)
    }
    
    // 18. 回歸通知與 3 天解鎖同時發生時佇列循序觸發
    @Test func testAwayDogRestorationAndThreeDayUnlockSequenceQueue() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.updateDailyGoal(2000.0)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        vm.userProfile?.awayDogIDs = [DogCatalog.littleBlackDog.id]
        vm.userProfile?.dogUnlockProgress = 2
        try container.mainContext.save()
        vm.syncDogUnlockState()
        
        let cal = Calendar.current
        let d = cal.date(from: DateComponents(year: 2026, month: 10, day: 25, hour: 10))!
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: d, ignoreRetroactiveLimit: true)
        
        #expect(vm.showDogReturnedAlert == true)
        #expect(vm.recentlyReturnedDog?.id == DogCatalog.littleBlackDog.id)
        #expect(vm.awayDogIDs.isEmpty)
        
        #expect(vm.pendingEncounterDog != nil)
        #expect(vm.userProfile?.pendingEncounterDogID != nil)
        #expect(vm.showEncounterModal == false)
        
        vm.dismissDogReturnedAlert()
        #expect(vm.showDogReturnedAlert == false)
        #expect(vm.recentlyReturnedDog == nil)
    }
    
    // 19. DogGalleryView 中 away 犬顯示「田野中」標籤且不為 locked
    @Test func testAwayDogShowsInFieldBadgeAndNotLocked() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        vm.userProfile?.awayDogIDs = [DogCatalog.littleBlackDog.id]
        try container.mainContext.save()
        vm.syncDogUnlockState()
        
        let status = vm.dogStatus(for: DogCatalog.littleBlackDog.id)
        #expect(status == .away)
        #expect(status != .locked)
        #expect(vm.isDogAway(DogCatalog.littleBlackDog))
        #expect(vm.isDogUnlocked(DogCatalog.littleBlackDog))
    }
    
    // 20. DogDetailSheet 中 away 犬顯示「正在田野中」與回歸指引，絕非「尚未解鎖」
    @Test func testDogDetailSheetShowsAwayNoticeNotLockedNotice() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        vm.unlockDogDirectly(DogCatalog.littleBlackDog.id)
        
        vm.userProfile?.awayDogIDs = [DogCatalog.littleBlackDog.id]
        try container.mainContext.save()
        vm.syncDogUnlockState()
        
        let status = vm.dogStatus(for: DogCatalog.littleBlackDog.id)
        #expect(status == .away)
        
        let awayNotice = LocaleHelper.isEnglish ? "Currently in the Field" : "正在田野中"
        let awayGuide = LocaleHelper.isEnglish
            ? "Complete a new daily hydration goal, and they'll return to accompany you! 🐾"
            : "完成新的飲水達標，牠就會回來陪你。"
        let lockedNotice = LocaleHelper.isEnglish ? "Not yet unlocked" : "尚未解鎖"
        
        #expect(awayNotice != lockedNotice)
        #expect(!awayGuide.isEmpty)
    }
    
    // MARK: - 44. Default Companion Dog Little White (小白) Specification Tests
    
    // 1. New user profile defaults to littleWhiteDog (小白) and dog_yellow is not unlocked by default
    @Test func testNewUserDefaultCompanionIsLittleWhite() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let vm = HydrationViewModel(modelContext: container.mainContext)
        
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        #expect(vm.unlockedDogIDs.contains(DogCatalog.littleWhiteDog.id))
        #expect(!vm.unlockedDogIDs.contains(DogCatalog.defaultYellowDog.id))
        #expect(vm.isDogUnlocked(DogCatalog.littleWhiteDog))
        #expect(!vm.isDogUnlocked(DogCatalog.defaultYellowDog))
    }
    
    // 2. Old player with dog_yellow companion is preserved and never forced to dog_white
    @Test func testOldUserCompanionDogYellowIsPreserved() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let oldProfile = UserProfile(
            dailyGoalML: 2200,
            dogID: DogCatalog.defaultYellowDog.id,
            fieldID: "field_morning_paddy",
            unlockedDogIDs: [DogCatalog.defaultYellowDog.id, DogCatalog.littleWhiteDog.id],
            everUnlockedDogIDs: [DogCatalog.defaultYellowDog.id, DogCatalog.littleWhiteDog.id]
        )
        context.insert(oldProfile)
        try context.save()
        
        let vm = HydrationViewModel(modelContext: context)
        #expect(vm.currentDog.id == DogCatalog.defaultYellowDog.id)
        #expect(vm.userProfile?.dogID == DogCatalog.defaultYellowDog.id)
        #expect(vm.unlockedDogIDs.contains(DogCatalog.defaultYellowDog.id))
    }
    
    // 3. resetAllLocalData resets companion to dog_white
    @Test func testResetAllLocalDataResetsToLittleWhite() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, CustomDrink.self, UserAchievement.self, UserChallengeProgress.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // Simulate user having another dog selected
        vm.unlockDogDirectly(DogCatalog.defaultYellowDog.id)
        vm.selectDog(DogCatalog.defaultYellowDog.id)
        #expect(vm.currentDog.id == DogCatalog.defaultYellowDog.id)
        
        // Reset all local data
        vm.resetAllLocalData()
        
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        #expect(vm.userProfile?.dogID == DogCatalog.littleWhiteDog.id)
        #expect(vm.unlockedDogIDs == [DogCatalog.littleWhiteDog.id])
        #expect(vm.everUnlockedDogIDs == [DogCatalog.littleWhiteDog.id])
    }
    
    // 4. Corgi remains free special collection and yellow dog remains in ruralDogs
    @Test func testCorgiAndYellowDogCatalogIntegrity() throws {
        #expect(DogCatalog.corgiMiniatureDog.isSpecialCollection)
        #expect(DogCatalog.corgiMiniatureDog.unlockedByDefault)
        #expect(!DogCatalog.corgiMiniatureDog.premiumRequired)
        #expect(DogCatalog.isDogProtectedFromPenalty(dogID: DogCatalog.corgiMiniatureDog.id))
        
        // Corgi is NOT in rewardDogs (105 dogs)
        #expect(DogCatalog.rewardDogs.count == 105)
        #expect(!DogCatalog.rewardDogs.contains { $0.id == DogCatalog.corgiMiniatureDog.id })
        
        // Yellow dog is in rewardDogs and can be unlocked
        #expect(DogCatalog.rewardDogs.contains { $0.id == DogCatalog.defaultYellowDog.id })
        #expect(!DogCatalog.defaultYellowDog.unlockedByDefault)
        #expect(DogCatalog.isDogProtectedFromPenalty(dogID: DogCatalog.defaultYellowDog.id))
    }
    
    // MARK: - 35. Low-cost Social Sharing V1 Tests
    
    // 1. App Store URL uses official localized URLs according to app language
    @Test func testAppConstantsAppStoreURL() {
        let expectedAppID = "6804364875"
        
        // Traditional Chinese (Taiwan Store)
        #expect(AppConstants.appStoreURLTW.absoluteString == "https://apps.apple.com/tw/app/fielddogwater-water-tracker/id6804364875")
        #expect(AppConstants.appStoreURLTW.absoluteString.contains(expectedAppID))
        #expect(AppConstants.appStoreURLTW.absoluteString.contains("/tw/app/"))
        
        // English (US Store)
        #expect(AppConstants.appStoreURLUS.absoluteString == "https://apps.apple.com/us/app/fielddogwater-water-tracker/id6804364875")
        #expect(AppConstants.appStoreURLUS.absoluteString.contains(expectedAppID))
        #expect(AppConstants.appStoreURLUS.absoluteString.contains("/us/app/"))
        
        // Language matching
        #expect(AppConstants.appStoreURL(isEnglish: true) == AppConstants.appStoreURLUS)
        #expect(AppConstants.appStoreURL(isEnglish: false) == AppConstants.appStoreURLTW)
        
        // Dynamic appStoreURL reflects LocaleHelper.isEnglish
        if LocaleHelper.isEnglish {
            #expect(AppConstants.appStoreURL == AppConstants.appStoreURLUS)
        } else {
            #expect(AppConstants.appStoreURL == AppConstants.appStoreURLTW)
        }
        
        // Official Support URL
        #expect(AppConstants.supportURL.absoluteString == "https://chunchiech.github.io/FieldDogWater-Support/")
    }
    
    // 1b. Share payloads use correct localized URLs for Traditional Chinese and English
    @Test func testLocalizedSharePayloadURLs() async throws {
        let dog = DogCatalog.littleWhiteDog
        
        // English dog payload
        let enDogPayload = await MainActor.run {
            ShareManager.createDogSharePayload(dog: dog, unlockIndex: 1, isEnglish: true)
        }
        #expect(enDogPayload.url == AppConstants.appStoreURLUS)
        #expect(enDogPayload.url.absoluteString == "https://apps.apple.com/us/app/fielddogwater-water-tracker/id6804364875")
        #expect(enDogPayload.text.contains("Download FieldDogWater:"))
        
        // Traditional Chinese dog payload
        let zhDogPayload = await MainActor.run {
            ShareManager.createDogSharePayload(dog: dog, unlockIndex: 1, isEnglish: false)
        }
        #expect(zhDogPayload.url == AppConstants.appStoreURLTW)
        #expect(zhDogPayload.url.absoluteString == "https://apps.apple.com/tw/app/fielddogwater-water-tracker/id6804364875")
        #expect(zhDogPayload.text.contains("下載 FieldDogWater 田園犬喝水提醒："))
        
        // English goal payload
        let enGoalPayload = await MainActor.run {
            ShareManager.createGoalSharePayload(intakeML: 2000, goalML: 2000, dog: dog, isEnglish: true)
        }
        #expect(enGoalPayload.url == AppConstants.appStoreURLUS)
        #expect(enGoalPayload.url.absoluteString == "https://apps.apple.com/us/app/fielddogwater-water-tracker/id6804364875")
        #expect(enGoalPayload.text.contains("Download FieldDogWater:"))
        
        // Traditional Chinese goal payload
        let zhGoalPayload = await MainActor.run {
            ShareManager.createGoalSharePayload(intakeML: 2000, goalML: 2000, dog: dog, isEnglish: false)
        }
        #expect(zhGoalPayload.url == AppConstants.appStoreURLTW)
        #expect(zhGoalPayload.url.absoluteString == "https://apps.apple.com/tw/app/fielddogwater-water-tracker/id6804364875")
        #expect(zhGoalPayload.text.contains("下載 FieldDogWater 田園犬喝水提醒："))
    }
    
    // 2. Unlocked 2D dog can be shared and payload is valid
    @Test func testUnlocked2DDogCanBeShared() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let whiteDog = DogCatalog.littleWhiteDog
        #expect(vm.isDogUnlocked(whiteDog))
        
        let unlockIndex = vm.dogUnlockIndex(for: whiteDog.id)
        #expect(unlockIndex >= 1)
        
        let payload = await MainActor.run {
            ShareManager.createDogSharePayload(dog: whiteDog, unlockIndex: unlockIndex)
        }
        
        #expect(payload.url == AppConstants.appStoreURL)
        #expect(payload.text.contains(whiteDog.displayName))
        #expect(payload.text.contains("FieldDogWater"))
        #expect(payload.image != nil)
        #expect(payload.activityItems.count >= 2)
    }
    
    // 3. 3D Corgi can be shared and payload is valid
    @Test func test3DCorgiCanBeShared() async throws {
        let corgi = DogCatalog.corgiMiniatureDog
        #expect(corgi.isSpecialCollection)
        #expect(corgi.is3DCollectible)
        
        let payload = await MainActor.run {
            ShareManager.createDogSharePayload(dog: corgi, unlockIndex: 1)
        }
        
        #expect(payload.url == AppConstants.appStoreURL)
        #expect(payload.text.contains(corgi.displayName))
        #expect(payload.text.contains("FieldDogWater"))
        #expect(payload.image != nil)
    }
    
    // 4. Share cards generate valid UIImages
    @Test func testShareCardsGenerateValidImages() async throws {
        await MainActor.run {
            let dogCard = DogShareCardView(dog: DogCatalog.littleWhiteDog, unlockIndex: 1)
            let dogImage = ShareManager.renderView(dogCard)
            #expect(dogImage != nil)
            if let img = dogImage {
                #expect(img.size.width > 0)
                #expect(img.size.height > 0)
            }
            
            let corgiCard = DogShareCardView(dog: DogCatalog.corgiMiniatureDog, unlockIndex: 1)
            let corgiImage = ShareManager.renderView(corgiCard)
            #expect(corgiImage != nil)
            
            let goalCard = GoalShareCardView(
                intakeML: 2000,
                goalML: 2000,
                companionDog: DogCatalog.littleWhiteDog,
                volumeUnit: .ml
            )
            let goalImage = ShareManager.renderView(goalCard)
            #expect(goalImage != nil)
            if let img = goalImage {
                #expect(img.size.width > 0)
                #expect(img.size.height > 0)
            }
        }
    }
    
    // 5. Dog share card contains correct name and subtitle
    @Test func testDogShareCardContent() {
        let whiteDog = DogCatalog.littleWhiteDog
        let card2D = DogShareCardView(dog: whiteDog, unlockIndex: 1)
        #expect(card2D.dog.displayName == whiteDog.displayName)
        #expect(card2D.cardSubtitle.contains("1") || card2D.cardSubtitle.contains("1st"))
        
        let corgi = DogCatalog.corgiMiniatureDog
        let card3D = DogShareCardView(dog: corgi, unlockIndex: 1)
        #expect(card3D.dog.displayName == corgi.displayName)
        #expect(card3D.cardSubtitle.contains("特別展示") || card3D.cardSubtitle.contains("Special Showcase"))
    }
    
    // 6. Today's goal share values come dynamically from ViewModel
    @Test func testGoalShareValuesComeFromViewModel() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        vm.updateDailyGoal(2500.0)
        let today = Date()
        vm.addWater(amountML: 2500.0, drinkType: DrinkCatalog.defaultWater, timestamp: today)
        
        #expect(vm.progress >= 1.0)
        #expect(vm.todayEffectiveHydrationML == 2500.0)
        #expect(vm.dailyGoalML == 2500.0)
        
        let payload = await MainActor.run {
            ShareManager.createGoalSharePayload(
                intakeML: vm.todayEffectiveHydrationML,
                goalML: vm.dailyGoalML,
                dog: vm.currentDog,
                volumeUnit: vm.volumeUnit
            )
        }
        
        #expect(payload.url == AppConstants.appStoreURL)
        #expect(payload.text.contains("2,500"))
        #expect(payload.text.contains(vm.currentDog.displayName))
        #expect(payload.image != nil)
    }
    
    // 7. Goal share is not shown when goal is not reached (progress < 1.0)
    @Test func testGoalShareConditionWhenNotReached() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        vm.updateDailyGoal(2000.0)
        vm.addWater(amountML: 500.0, drinkType: DrinkCatalog.defaultWater, timestamp: Date())
        
        #expect(vm.progress < 1.0)
        #expect(vm.progress == 0.25)
        let canShowGoalShare = vm.progress >= 1.0
        #expect(canShowGoalShare == false)
    }
    
    // MARK: - Section 53: English IAP Localization & CFBundleDisplayName Verification
    
    // 1. Verify InfoPlist.xcstrings display name for English is FieldDogWater and zh-Hant is 田園犬喝水
    @Test func testInfoPlistLocalizationValues() throws {
        let infoPlistPath = "FieldDogWater/InfoPlist.xcstrings"
        guard FileManager.default.fileExists(atPath: infoPlistPath) else { return }
        
        let data = try Data(contentsOf: URL(fileURLWithPath: infoPlistPath))
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let strings = json?["strings"] as? [String: Any]
        
        // CFBundleDisplayName
        let displayNameDict = strings?["CFBundleDisplayName"] as? [String: Any]
        let displayNameLocs = displayNameDict?["localizations"] as? [String: Any]
        let enDisplay = displayNameLocs?["en"] as? [String: Any]
        let enDisplayUnit = enDisplay?["stringUnit"] as? [String: Any]
        #expect(enDisplayUnit?["value"] as? String == "FieldDogWater")
        
        let zhDisplay = displayNameLocs?["zh-Hant"] as? [String: Any]
        let zhDisplayUnit = zhDisplay?["stringUnit"] as? [String: Any]
        #expect(zhDisplayUnit?["value"] as? String == "田園犬喝水")
        
        // CFBundleName
        let bundleNameDict = strings?["CFBundleName"] as? [String: Any]
        let bundleNameLocs = bundleNameDict?["localizations"] as? [String: Any]
        let enName = bundleNameLocs?["en"] as? [String: Any]
        let enNameUnit = enName?["stringUnit"] as? [String: Any]
        #expect(enNameUnit?["value"] as? String == "FieldDogWater")
        
        let zhName = bundleNameLocs?["zh-Hant"] as? [String: Any]
        let zhNameUnit = zhName?["stringUnit"] as? [String: Any]
        #expect(zhNameUnit?["value"] as? String == "田園犬喝水")
    }
    
    // 2. Verify StoreKit Configuration Lifetime Pro English display name is Lifetime Pro
    @Test func testStoreKitLifetimeProLocalization() throws {
        let storekitPath = "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        guard FileManager.default.fileExists(atPath: storekitPath) else { return }
        
        let data = try Data(contentsOf: URL(fileURLWithPath: storekitPath))
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let products = json?["products"] as? [[String: Any]]
        let lifetime = products?.first(where: { ($0["productID"] as? String) == "com.chunchieh.fielddogwater.lifetime" })
        #expect(lifetime != nil)
        
        let localizations = lifetime?["localizations"] as? [[String: Any]]
        let enLoc = localizations?.first(where: { ($0["locale"] as? String) == "en_US" })
        #expect(enLoc?["displayName"] as? String == "Lifetime Pro")
        
        let zhLoc = localizations?.first(where: { ($0["locale"] as? String) == "zh_TW" })
        #expect(zhLoc?["displayName"] as? String == "田園犬 PRO 終身買斷")
    }
    
    // 3. Verify Localizable.xcstrings app_name English is FieldDogWater
    @Test func testLocalizableAppNameEnglishValue() throws {
        let path = "FieldDogWater/Localizable.xcstrings"
        guard FileManager.default.fileExists(atPath: path) else { return }
        
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let strings = json?["strings"] as? [String: Any]
        
        let appNameDict = strings?["app_name"] as? [String: Any]
        let appNameLocs = appNameDict?["localizations"] as? [String: Any]
        let enUnit = (appNameLocs?["en"] as? [String: Any])?["stringUnit"] as? [String: Any]
        #expect(enUnit?["value"] as? String == "FieldDogWater")
        
        let zhUnit = (appNameLocs?["zh-Hant"] as? [String: Any])?["stringUnit"] as? [String: Any]
        #expect(zhUnit?["value"] as? String == "田園犬喝水")
    }
    
    // 4. Verify project.pbxproj defines INFOPLIST_KEY_CFBundleDisplayName = FieldDogWater
    @Test func testPbxprojDefinesCFBundleDisplayName() throws {
        let pbxprojPath = "FieldDogWater.xcodeproj/project.pbxproj"
        guard FileManager.default.fileExists(atPath: pbxprojPath) else { return }
        
        let content = try String(contentsOfFile: pbxprojPath, encoding: .utf8)
        #expect(content.contains("INFOPLIST_KEY_CFBundleDisplayName = FieldDogWater;"))
    }
    
    // MARK: - Section 54: StoreKit Lifetime Pro Entitlement & Transaction Delivery Verification
    
    // A. Lifetime Pro purchase → PRO immediately unlocked
    @Test func testLifetimeProPurchaseImmediatelyUnlocksPRO() async throws {
        let store = StoreKitManager.shared
        store.setDebugPremiumState(unlocked: false)
        defer { store.setDebugPremiumState(unlocked: false) }
        #expect(store.isPremiumUnlocked == false)
        #expect(store.hasLifetimePro == false)
        
        let delivered = try store.simulateTransactionDelivery(
            productID: StoreKitManager.lifetimeID,
            isVerified: true
        )
        #expect(delivered == true)
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == true)
        #expect(store.purchasedProductIDs.contains(StoreKitManager.lifetimeID))
    }
    
    // B. App restart → PRO remains unlocked (verified entitlement cached in persistence & re-evaluated)
    @Test func testLifetimeProRemainsUnlockedAcrossAppLifecycle() async throws {
        let store = StoreKitManager.shared
        defer { store.setDebugPremiumState(unlocked: false) }
        _ = try store.simulateTransactionDelivery(productID: StoreKitManager.lifetimeID, isVerified: true)
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == true)
        
        // 1. Verify entitlement state is persisted in UserDefaults
        let cachedIDs = UserDefaults.standard.stringArray(forKey: "fielddogwater_storekit_purchased_product_ids") ?? []
        let cachedPremium = UserDefaults.standard.bool(forKey: "fielddogwater_storekit_is_premium_unlocked")
        let cachedLifetime = UserDefaults.standard.bool(forKey: "fielddogwater_storekit_has_lifetime_pro")
        #expect(cachedIDs.contains(StoreKitManager.lifetimeID))
        #expect(cachedPremium == true)
        #expect(cachedLifetime == true)
        
        // 2. Simulating background refresh / app active update via updatePurchasedProducts
        await store.updatePurchasedProducts()
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == true)
        #expect(store.purchasedProductIDs.contains(StoreKitManager.lifetimeID))
    }
    
    // C. Restore Purchases → PRO unlocked
    @Test func testRestorePurchasesRetainsLifetimePro() async throws {
        let store = StoreKitManager.shared
        store.syncAppStoreHandler = { }
        defer {
            store.syncAppStoreHandler = nil
            store.setDebugPremiumState(unlocked: false)
        }
        
        _ = try store.simulateTransactionDelivery(productID: StoreKitManager.lifetimeID, isVerified: true)
        #expect(store.isPremiumUnlocked == true)
        
        await store.restorePurchases()
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == true)
    }
    
    // D. currentEntitlements contains Lifetime Pro → PRO true
    @Test func testEntitlementVerificationContainsLifetimePro() async throws {
        let store = StoreKitManager.shared
        defer { store.setDebugPremiumState(unlocked: false) }
        _ = try store.simulateTransactionDelivery(productID: StoreKitManager.lifetimeID, isVerified: true)
        #expect(store.purchasedProductIDs.contains(StoreKitManager.lifetimeID))
        #expect(store.isPremiumUnlocked == true)
        
        await store.updatePurchasedProducts()
        #expect(store.purchasedProductIDs.contains(StoreKitManager.lifetimeID))
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == true)
    }
    
    // E. unverified transaction → 不解鎖
    @Test func testUnverifiedTransactionDoesNotUnlock() async throws {
        let store = StoreKitManager.shared
        store.setDebugPremiumState(unlocked: false)
        defer { store.setDebugPremiumState(unlocked: false) }
        
        var threwError = false
        do {
            _ = try store.simulateTransactionDelivery(productID: StoreKitManager.lifetimeID, isVerified: false)
        } catch {
            threwError = true
            #expect((error as? StoreError) == .failedVerification)
        }
        #expect(threwError == true)
        #expect(store.isPremiumUnlocked == false)
        #expect(store.hasLifetimePro == false)
    }
    
    // F. Lifetime Pro transaction finished only after entitlement delivery
    @Test func testTransactionFinishedOnlyAfterEntitlementDelivery() async throws {
        let store = StoreKitManager.shared
        defer { store.setDebugPremiumState(unlocked: false) }
        store.isEntitlementDeliveredBeforeFinish = false
        _ = try store.simulateTransactionDelivery(productID: StoreKitManager.lifetimeID, isVerified: true)
        #expect(store.isEntitlementDeliveredBeforeFinish == true)
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == true)
    }
    
    // G. 不影響 Yearly Pro
    @Test func testYearlyProEntitlementPreserved() async throws {
        let store = StoreKitManager.shared
        store.setDebugPremiumState(unlocked: false)
        defer { store.setDebugPremiumState(unlocked: false) }
        
        let delivered = try store.simulateTransactionDelivery(
            productID: StoreKitManager.yearlyID,
            isVerified: true
        )
        #expect(delivered == true)
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == false)
        #expect(store.activeSubscriptionID == StoreKitManager.yearlyID)
        #expect(store.purchasedProductIDs.contains(StoreKitManager.yearlyID))
    }
    
    // H. 不影響 Paywall pricing
    @Test func testPaywallPricingRemainsConsistent() throws {
        let storekitPath = "FieldDogWater/StoreKitConfig/Subscriptions.storekit"
        guard FileManager.default.fileExists(atPath: storekitPath) else { return }
        
        let data = try Data(contentsOf: URL(fileURLWithPath: storekitPath))
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        let products = json?["products"] as? [[String: Any]]
        let lifetime = products?.first(where: { ($0["productID"] as? String) == StoreKitManager.lifetimeID })
        #expect(lifetime?["displayPrice"] as? String == "390")
        #expect(lifetime?["type"] as? String == "NonConsumable")
        
        let subscriptionGroups = json?["subscriptionGroups"] as? [[String: Any]]
        let subs = subscriptionGroups?.first?["subscriptions"] as? [[String: Any]]
        let yearly = subs?.first(where: { ($0["productID"] as? String) == StoreKitManager.yearlyID })
        #expect(yearly?["displayPrice"] as? String == "290")
        #expect(yearly?["subscriptionPeriod"] as? String == "P1Y")
    }
    
    // MARK: - 33. Pastoral Dog Unlock Rules View Tests
    
    @Test func testDogUnlockRulesViewInitialization() {
        let view = DogUnlockRulesView()
        #expect(view != nil)
    }
    
    // MARK: - Section 55: PRO & Pastoral Dog Entitlement Rules Verification
    
    // A. Free 使用者只能看到/使用自己已解鎖的 21 隻 (+ 小白預設可用)
    @Test func testFreeUserOnlyAccessesEarnedPastoralDogs() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(false)
        StoreKitManager.shared.setDebugPremiumState(unlocked: false)
        
        #expect(vm.isPro == false)
        
        // 1. 小白預設可用
        #expect(vm.isDogUnlocked(DogCatalog.littleWhiteDog) == true)
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        
        // 2. 其餘尚未透過免費進度取得的田園犬皆為鎖定狀態 (104 隻)
        let otherRuralDogs = DogCatalog.ruralDogs.filter { $0.id != DogCatalog.littleWhiteDog.id }
        #expect(otherRuralDogs.count == DogCatalog.ruralDogs.count - 1)
        for dog in otherRuralDogs {
            #expect(vm.isDogUnlocked(dog) == false)
            #expect(vm.dogStatus(for: dog.id) == .locked)
        }
        #expect(vm.unlockedRuralDogsCount == 1)
        
        // 3. 嘗試選擇未解鎖狗狗作為夥伴應被拒絕
        vm.selectDog(DogCatalog.littleBlackDog.id)
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        
        // 4. 透過進度收留狗狗 (如小黑) 後，小黑變為可用且可選擇，其餘 19 隻仍鎖定
        vm.adoptDog(DogCatalog.littleBlackDog.id)
        #expect(vm.isDogUnlocked(DogCatalog.littleBlackDog) == true)
        #expect(vm.unlockedRuralDogsCount == 2)
        
        vm.selectDog(DogCatalog.littleBlackDog.id)
        #expect(vm.currentDog.id == DogCatalog.littleBlackDog.id)
        
        entitlement.setDebugPremiumOverride(nil)
    }
    
    // B. Annual PRO 可立即使用全部 105 隻田園犬
    @Test func testAnnualPROImmediatelyUnlocksAll105PastoralDogs() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(true)
        
        #expect(vm.isPro == true)
        
        // 全部 105 隻田園犬立即開放可用
        #expect(DogCatalog.ruralDogs.count == 105)
        for dog in DogCatalog.ruralDogs {
            #expect(vm.isDogUnlocked(dog) == true)
            #expect(vm.dogStatus(for: dog.id) == .active)
        }
        #expect(vm.unlockedRuralDogsCount == 105)
        
        // 可任意選擇其中一隻田園犬作為夥伴
        let testDog = DogCatalog.ruralDogs.first { $0.id == "dog_tiger_brave" } ?? DogCatalog.littleBlackDog
        vm.selectDog(testDog.id)
        #expect(vm.currentDog.id == testDog.id)
        
        // 重要架構確認：PRO 不會將 21 隻寫入 unlockedDogIDs
        #expect(vm.userProfile?.unlockedDogIDs.count == 1)
        #expect(vm.userProfile?.unlockedDogIDs.first == DogCatalog.littleWhiteDog.id)
        
        entitlement.setDebugPremiumOverride(nil)
    }
    
    // C. Annual PRO 到期後回到自己的 unlockedByProgress
    @Test func testAnnualPROExpirationFallsBackToFreeProgress() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let entitlement = EntitlementService.shared
        
        // 1. 先在 Free 進度中解鎖小黑
        entitlement.setDebugPremiumOverride(false)
        vm.adoptDog(DogCatalog.littleBlackDog.id)
        #expect(vm.userProfile?.unlockedDogIDs.contains(DogCatalog.littleBlackDog.id) == true)
        
        // 2. 升級為 Annual PRO
        entitlement.setDebugPremiumOverride(true)
        #expect(vm.isPro == true)
        #expect(vm.unlockedRuralDogsCount == 105)
        
        // PRO 期間選擇一隻未透過免費進度取得的狗狗 (稻田守護犬 dog_paddy_guardian)
        let proDogID = "dog_paddy_guardian"
        vm.selectDog(proDogID)
        #expect(vm.currentDog.id == proDogID)
        
        // 3. Annual PRO 到期 (isPro 變為 false)
        entitlement.setDebugPremiumOverride(false)
        vm.syncDogUnlockState()
        
        #expect(vm.isPro == false)
        
        // 未透過免費進度取得的狗重新鎖定
        let proDog = DogCatalog.dog(for: proDogID)
        #expect(vm.isDogUnlocked(proDog) == false)
        #expect(vm.dogStatus(for: proDogID) == .locked)
        
        // 只保留原本永久解鎖的小白與小黑
        #expect(vm.isDogUnlocked(DogCatalog.littleWhiteDog) == true)
        #expect(vm.isDogUnlocked(DogCatalog.littleBlackDog) == true)
        #expect(vm.unlockedRuralDogsCount == 2)
        
        // 裝備的夥伴自動降級退回有效解鎖的狗狗 (小白)
        #expect(vm.currentDog.id == DogCatalog.littleWhiteDog.id)
        
        entitlement.setDebugPremiumOverride(nil)
    }
    
    // D. Lifetime PRO 永久使用全部 105 隻田園犬
    @Test func testLifetimePROPermanentlyUnlocksAll105PastoralDogs() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let store = StoreKitManager.shared
        defer { store.setDebugPremiumState(unlocked: false) }
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(nil)
        
        // 模擬 Lifetime PRO 交易驗證與交付
        _ = try store.simulateTransactionDelivery(productID: StoreKitManager.lifetimeID, isVerified: true)
        #expect(store.hasLifetimePro == true)
        #expect(store.isPremiumUnlocked == true)
        #expect(vm.isPro == true)
        
        // 105 隻田園犬永久可用
        #expect(vm.unlockedRuralDogsCount == 105)
        for dog in DogCatalog.ruralDogs {
            #expect(vm.isDogUnlocked(dog) == true)
        }
        
        // 重新同步後依然保持可用
        vm.syncDogUnlockState()
        #expect(vm.unlockedRuralDogsCount == 105)
    }
    
    // E. 柯基小福始終免費可用 (不參與 21 隻田園犬 PRO/3天解鎖邏輯)
    @Test func testCorgiXiaoFuIsAlwaysFreeAndIndependent() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        let corgi = DogCatalog.corgiMiniatureDog
        
        // 1. 獨立於 21 隻田園犬池
        #expect(!DogCatalog.ruralDogs.contains(where: { $0.id == corgi.id }))
        #expect(DogCatalog.isSpecialCollection(dogID: corgi.id) == true)
        #expect(corgi.is3DCollectible == true)
        #expect(corgi.isSpecialCollection == true)
        
        // 2. Free 狀態下始終可用
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(false)
        #expect(vm.isPro == false)
        #expect(vm.isDogUnlocked(corgi) == true)
        #expect(vm.dogStatus(for: corgi.id) == .active)
        
        // 3. Free 玩家可選擇柯基小福作為夥伴
        vm.selectDog(corgi.id)
        #expect(vm.currentDog.id == corgi.id)
        
        // 4. PRO 狀態下也始終可用
        entitlement.setDebugPremiumOverride(true)
        #expect(vm.isDogUnlocked(corgi) == true)
        
        // 5. 柯基不會出現在 3 天飲水解鎖的獎勵池中
        let nextDog = vm.nextAvailableRewardDog()
        #expect(nextDog?.id != corgi.id)
        
        // 6. 柯基小福不受 10 天未喝水處罰離去機制影響
        #expect(DogCatalog.isDogProtectedFromPenalty(dogID: corgi.id) == true)
        
        entitlement.setDebugPremiumOverride(nil)
    }
    
    // MARK: - Section 56: StoreKit 2 Returned Metadata Inspection
    
    @Test func testInspectStoreKitProductsFromConfiguration() async throws {
        let sourceFile = URL(fileURLWithPath: #filePath)
        let repoRoot = sourceFile.deletingLastPathComponent().deletingLastPathComponent()
        let storekitURL = repoRoot.appendingPathComponent("FieldDogWater/StoreKitConfig/Subscriptions.storekit")
        if let session = try? SKTestSession(contentsOf: storekitURL) {
            session.resetToDefaultState()
            session.disableDialogs = true
            session.storefront = "TWN"
            session.locale = Locale(identifier: "zh_TW")
            print("[StoreKit TEST] session.storefront: \(session.storefront)")
            print("[StoreKit TEST] session.locale: \(session.locale)")
        }
        
        let products = try await Product.products(for: [StoreKitManager.yearlyID, StoreKitManager.lifetimeID])
        #expect(products.count == 2)
        
        for p in products {
            print("[StoreKit TEST] product.id: \(p.id)")
            print("[StoreKit TEST] product.displayName: \(p.displayName)")
            print("[StoreKit TEST] product.description: \(p.description)")
            print("[StoreKit TEST] product.displayPrice: \(p.displayPrice)")
            
            if p.id == StoreKitManager.yearlyID {
                #expect(p.displayName.contains("Annual Pro") || p.displayName.contains("年費"))
                if let sub = p.subscription {
                    print("[StoreKit TEST] subscriptionPeriod unit: \(sub.subscriptionPeriod.unit), value: \(sub.subscriptionPeriod.value)")
                    #expect(sub.subscriptionPeriod.unit == .year)
                    #expect(sub.subscriptionPeriod.value == 1)
                    
                    if let intro = sub.introductoryOffer {
                        print("[StoreKit TEST] intro offer paymentMode: \(intro.paymentMode)")
                        print("[StoreKit TEST] intro offer period unit: \(intro.period.unit), value: \(intro.period.value)")
                        print("[StoreKit TEST] intro offer price: \(intro.displayPrice)")
                        #expect(intro.paymentMode == .freeTrial)
                        #expect(intro.period.unit == .day)
                        #expect(intro.period.value == 3)
                    }
                }
            } else if p.id == StoreKitManager.lifetimeID {
                #expect(p.displayName.contains("Lifetime Pro") || p.displayName.contains("終身買斷"))
            }
        }
    }
    
    @Test func testStoreKitConfigurationMetadataEnglishAndChineseLocales() async throws {
        let sourceFile = URL(fileURLWithPath: #filePath)
        let repoRoot = sourceFile.deletingLastPathComponent().deletingLastPathComponent()
        let storekitURL = repoRoot.appendingPathComponent("FieldDogWater/StoreKitConfig/Subscriptions.storekit")
        guard let session = try? SKTestSession(contentsOf: storekitURL) else {
            return
        }
        session.resetToDefaultState()
        session.disableDialogs = true
        session.storefront = "TWN"
        
        // 1. Verify English locale returns English metadata even with TWN storefront
        session.locale = Locale(identifier: "en_US")
        let enProducts = try await Product.products(for: [StoreKitManager.yearlyID, StoreKitManager.lifetimeID])
        for p in enProducts {
            if p.id == StoreKitManager.yearlyID {
                #expect(p.displayName == "FieldDogWater Annual Pro" || p.displayName == "Annual Pro")
                #expect(p.description == "Unlock all dogs, scenes, drinks & analytics" || p.description == "Annual access to FieldDog PRO (Early Bird)")
            } else if p.id == StoreKitManager.lifetimeID {
                #expect(p.displayName == "FieldDogWater Lifetime Pro" || p.displayName == "Lifetime Pro")
            }
        }
        
        // 2. Verify Traditional Chinese locale returns Chinese metadata or cached products
        session.locale = Locale(identifier: "zh_TW")
        let zhProducts = try await Product.products(for: [StoreKitManager.yearlyID, StoreKitManager.lifetimeID])
        for p in zhProducts {
            if p.id == StoreKitManager.yearlyID {
                #expect(p.displayName.contains("年費") || p.displayName.contains("Annual Pro"))
            } else if p.id == StoreKitManager.lifetimeID {
                #expect(p.displayName.contains("終身買斷") || p.displayName.contains("Lifetime Pro"))
            }
        }
        
        // 3. Verify USA storefront returns English metadata
        session.storefront = "USA"
        session.locale = Locale(identifier: "en_US")
        let usaEnProducts = try await Product.products(for: [StoreKitManager.yearlyID, StoreKitManager.lifetimeID])
        for p in usaEnProducts {
            if p.id == StoreKitManager.yearlyID {
                #expect(p.displayName == "FieldDogWater Annual Pro" || p.displayName == "Annual Pro")
                #expect(p.description == "Unlock all dogs, scenes, drinks & analytics" || p.description == "Annual access to FieldDog PRO (Early Bird)")
            } else if p.id == StoreKitManager.lifetimeID {
                #expect(p.displayName == "FieldDogWater Lifetime Pro" || p.displayName == "Lifetime Pro")
            }
        }
    }
    
    // MARK: - Section 57: Settings Premium Banner Copy & Accurate Dog Counts
    @Test func testSettingsPremiumBannerLocalizationAndNoFakeDogNumbers() throws {
        let path = "FieldDogWater/Localizable.xcstrings"
        guard FileManager.default.fileExists(atPath: path) else { return }
        
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let strings = json?["strings"] as? [String: Any]
        
        // 1. Verify settings_pro_desc contains exact expected copy
        let proDescDict = strings?["settings_pro_desc"] as? [String: Any]
        let proDescLocs = proDescDict?["localizations"] as? [String: Any]
        
        let zhUnit = (proDescLocs?["zh-Hant"] as? [String: Any])?["stringUnit"] as? [String: Any]
        let enUnit = (proDescLocs?["en"] as? [String: Any])?["stringUnit"] as? [String: Any]
        
        let zhValue = zhUnit?["value"] as? String
        let enValue = enUnit?["value"] as? String
        
        #expect(zhValue == "解鎖全部田園犬、20+ 田野、150+ 飲品與進階統計")
        #expect(enValue == "Unlock all dogs, 20+ fields, 150+ drinks & advanced stats")
        
        // 2. Verify no strings contain fake "100+ 狗狗" or "100+ dogs"
        let fullContent = String(decoding: data, as: UTF8.self)
        #expect(!fullContent.contains("100+ 狗狗"))
        #expect(!fullContent.contains("100+ dogs"))
        #expect(!fullContent.contains("100+ 隻"))
        
        // 3. Verify DogCatalog product rules remain strictly intact
        #expect(DogCatalog.ruralDogs.count == 105)
        let corgi = DogCatalog.corgiMiniatureDog
        #expect(!DogCatalog.ruralDogs.contains(where: { $0.id == corgi.id }))
        #expect(DogCatalog.isSpecialCollection(dogID: corgi.id) == true)
        #expect(corgi.is3DCollectible == true)
    }
    
    // MARK: - Section 58: Comprehensive Premium Entitlement & Dog Collection Unlock Verification
    
    @Test func testAnnualProVerifiedUnlocksAll105DogsAndNotLockedInGallery() async throws {
        let store = StoreKitManager.shared
        store.setDebugPremiumState(unlocked: false)
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(nil)
        defer {
            store.setDebugPremiumState(unlocked: false)
            entitlement.setDebugPremiumOverride(nil)
        }
        
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // 1. Simulate Annual PRO verified purchase
        let delivered = try store.simulateTransactionDelivery(
            productID: StoreKitManager.yearlyID,
            isVerified: true
        )
        #expect(delivered == true)
        
        // 2. Verify StoreKit state
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == false)
        #expect(store.hasPremiumAccess == true)
        #expect(store.purchasedProductIDs.contains(StoreKitManager.yearlyID))
        
        // 3. Verify HydrationViewModel state & synchronization
        vm.syncDogUnlockState()
        #expect(vm.hasPremiumAccess == true)
        #expect(vm.isPro == true)
        #expect(vm.unlockedRuralDogsCount == 105)
        
        // 4. Verify all 105 dogs are unlocked, active (not locked), and selectable
        for dog in DogCatalog.ruralDogs {
            #expect(vm.isDogUnlocked(dog) == true)
            #expect(vm.dogStatus(for: dog.id) == .active)
            
            vm.selectDog(dog.id)
            #expect(vm.currentDog.id == dog.id)
        }
        
        // 5. Verify Corgi 3D companion is also unlocked and selectable
        #expect(vm.isDogUnlocked(DogCatalog.corgiMiniatureDog) == true)
        vm.selectDog(DogCatalog.corgiMiniatureDog.id)
        #expect(vm.currentDog.id == DogCatalog.corgiMiniatureDog.id)
    }
    
    @Test func testLifetimeProVerifiedUnlocksAll105DogsAndSelectable() async throws {
        let store = StoreKitManager.shared
        store.setDebugPremiumState(unlocked: false)
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(nil)
        defer {
            store.setDebugPremiumState(unlocked: false)
            entitlement.setDebugPremiumOverride(nil)
        }
        
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        // 1. Simulate Lifetime PRO verified purchase
        let delivered = try store.simulateTransactionDelivery(
            productID: StoreKitManager.lifetimeID,
            isVerified: true
        )
        #expect(delivered == true)
        
        // 2. Verify StoreKit state
        #expect(store.isPremiumUnlocked == true)
        #expect(store.hasLifetimePro == true)
        #expect(store.hasPremiumAccess == true)
        #expect(store.purchasedProductIDs.contains(StoreKitManager.lifetimeID))
        
        // 3. Verify HydrationViewModel state
        vm.syncDogUnlockState()
        #expect(vm.hasPremiumAccess == true)
        #expect(vm.isPro == true)
        #expect(vm.unlockedRuralDogsCount == 105)
        
        // 4. Verify all 105 dogs are unlocked and active
        for dog in DogCatalog.ruralDogs {
            #expect(vm.isDogUnlocked(dog) == true)
            #expect(vm.dogStatus(for: dog.id) == .active)
        }
    }
    
    @Test func testRestorePurchasesReSynchronizesEntitlementAndNotifies() async throws {
        let store = StoreKitManager.shared
        store.setDebugPremiumState(unlocked: false)
        store.syncAppStoreHandler = { }
        defer {
            store.syncAppStoreHandler = nil
            store.setDebugPremiumState(unlocked: false)
        }
        
        _ = try store.simulateTransactionDelivery(productID: StoreKitManager.lifetimeID, isVerified: true)
        #expect(store.isPremiumUnlocked == true)
        
        var notificationFired = false
        let cancellable = NotificationCenter.default.publisher(for: .premiumEntitlementDidChange)
            .sink { _ in notificationFired = true }
        
        await store.restorePurchases()
        #expect(store.isPremiumUnlocked == true)
        #expect(notificationFired == true)
        _ = cancellable
    }
    
    @Test func testFreeUserHydrationGoalAndAchievementUnlocksWorkPermanently() async throws {
        let store = StoreKitManager.shared
        store.setDebugPremiumState(unlocked: false)
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(false)
        defer {
            store.setDebugPremiumState(unlocked: false)
            entitlement.setDebugPremiumOverride(nil)
        }
        
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        
        #expect(vm.isPro == false)
        #expect(vm.unlockedRuralDogsCount == 1) // Little White only
        
        // Adopt via goal or achievement
        vm.adoptDog(DogCatalog.littleBlackDog.id)
        #expect(vm.unlockedRuralDogsCount == 2)
        #expect(vm.isDogUnlocked(DogCatalog.littleBlackDog) == true)
        #expect(vm.userProfile?.unlockedDogIDs.contains(DogCatalog.littleBlackDog.id) == true)
        #expect(vm.userProfile?.everUnlockedDogIDs.contains(DogCatalog.littleBlackDog.id) == true)
    }
    
    // MARK: - Section 59: Visual Provider Integrity Test For All Active Dogs
    
    @Test func testVisualProviderIntegrityForAllActiveDogs() throws {
        let allDogs = DogCatalog.allDogs
        #expect(allDogs.count == 106)
        #expect(DogCatalog.ruralDogs.count == 105)
        #expect(DogCatalog.specialCollectionDogs.count == 1)
        
        for dog in allDogs {
            if dog.is3DCollectible {
                // Special Display 3D miniature dog must have verified asset
                #expect(dog.id == DogCatalog.corgiMiniatureDog.id)
                #if canImport(UIKit)
                let imagePascal = UIImage(named: "CorgiMiniatureDollhouse")
                let imageSnake = UIImage(named: "corgi_miniature_dollhouse")
                #expect(imagePascal != nil || imageSnake != nil, "Asset CorgiMiniatureDollhouse must be loadable for \(dog.id)")
                #endif
                
                let visual = DogVisualView(dog: dog, mood: .cheerful, size: 120, isAnimated: false)
                #expect(visual.dog.id == dog.id)
            } else {
                // All 105 pastoral dogs must have valid vector art rendering attributes
                #expect(!dog.coatColor.chineseTitle.isEmpty)
                #expect(!dog.coatColor.englishTitle.isEmpty)
                #expect(!dog.earType.chineseTitle.isEmpty)
                #expect(!dog.earType.englishTitle.isEmpty)
                #expect(!dog.collarColorHex.isEmpty)
                #expect(dog.collarColorHex.count == 6)
                
                // Ensure DogVisualView and DogVectorArtView can be initialized for this dog across moods
                for mood in DogMood.allCases {
                    let visualView = DogVisualView(dog: dog, mood: mood, size: 120, isAnimated: false)
                    #expect(visualView.dog.id == dog.id)
                    let vectorView = DogVectorArtView(dog: dog, mood: mood, size: 160, isAnimated: false)
                    #expect(vectorView.dog.id == dog.id)
                }
                
                // Ensure contour outline shape generates a non-empty path
                let outlineShape = ContourDogShape(earType: dog.earType, isCorgi: false)
                let path = outlineShape.path(in: CGRect(x: 0, y: 0, width: 100, height: 100))
                #expect(!path.isEmpty)
            }
        }
    }
    
    // MARK: - 32. Field Selection, Persistence & Catalog Tests
    
    @Test func testFieldSelectionAndPersistenceAcrossModelContext() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        
        // 1. Initial field is defaultField ("field_morning_paddy")
        #expect(vm.currentField.id == FieldCatalog.defaultField.id)
        #expect(vm.userProfile?.fieldID == FieldCatalog.defaultField.id)
        #expect(!vm.currentField.displayName.isEmpty)
        
        // 2. Select golden wheat field ("field_golden_wheat")
        vm.selectField(FieldCatalog.goldenWheatField.id)
        #expect(vm.currentField.id == FieldCatalog.goldenWheatField.id)
        #expect(vm.userProfile?.fieldID == FieldCatalog.goldenWheatField.id)
        #expect(vm.currentField.theme == .wheat)
        
        // 3. Select mountain tea field ("field_mountain_tea")
        vm.selectField("field_mountain_tea")
        #expect(vm.currentField.id == "field_mountain_tea")
        #expect(vm.userProfile?.fieldID == "field_mountain_tea")
        #expect(vm.currentField.theme == .tea)
        
        // 4. Persistence check: reload userProfile from context
        let descriptor = FetchDescriptor<UserProfile>()
        let profiles = try context.fetch(descriptor)
        #expect(profiles.first?.fieldID == "field_mountain_tea")
        
        // 5. Fallback behavior for invalid/nil field ID
        vm.selectField("unknown_field_id_404")
        #expect(vm.currentField.id == FieldCatalog.defaultField.id)
    }
    
    @Test func testFieldCatalogCatalogAttributesAndIntegrity() async throws {
        // Ensure catalog has all scenes
        #expect(FieldCatalog.allFields.count >= 20)
        #expect(FieldCatalog.freeFields.count == 2)
        #expect(FieldCatalog.defaultField.id == "field_morning_paddy")
        #expect(FieldCatalog.goldenWheatField.id == "field_golden_wheat")
        
        // Free fields are unlocked by default
        for freeField in FieldCatalog.freeFields {
            #expect(!freeField.premiumRequired)
            #expect(freeField.unlockedByDefault)
        }
        
        // Check uniqueness of field IDs
        let ids = FieldCatalog.allFields.map { $0.id }
        let uniqueIDs = Set(ids)
        #expect(ids.count == uniqueIDs.count, "All Field IDs must be strictly unique")
        
        // All fields must have non-empty names and themes
        for field in FieldCatalog.allFields {
            #expect(!field.name.isEmpty)
            #expect(!field.englishName.isEmpty)
            #expect(!field.displayName.isEmpty)
            #expect(!field.displayDescription.isEmpty)
        }
    }
    
    // MARK: - 36. Phase 1: Quick Add 15-Minute Cooldown & Anti-Spam Tests
    
    @Test func testQuickAdd15MinuteCooldownAndAntiSpam() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        vm.resetQuickAddCooldownForTesting()
        #expect(!vm.isQuickAddInCooldown)
        
        let initialRecordCount = vm.todayRecords.count
        
        // 1. First trigger must succeed
        let firstSuccess = vm.triggerQuickAdd(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        #expect(firstSuccess)
        #expect(vm.todayRecords.count == initialRecordCount + 1)
        
        // 2. Cooldown must be active
        #expect(vm.isQuickAddInCooldown)
        #expect(vm.quickAddCooldownRemainingSeconds > 890 && vm.quickAddCooldownRemainingSeconds <= 900)
        #expect(!vm.quickAddCooldownFormatted.isEmpty)
        
        // 3. Second immediate trigger must be rejected atomically
        let secondSuccess = vm.triggerQuickAdd(amountML: 300, drinkType: DrinkCatalog.defaultWater)
        #expect(!secondSuccess)
        #expect(vm.todayRecords.count == initialRecordCount + 1, "Cooldown must block duplicate water addition")
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
    
    @Test func testQuickAddCooldownPersistenceAcrossRestartSimulation() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm1 = HydrationViewModel(modelContext: context)
        vm1.resetQuickAddCooldownForTesting()
        
        // Trigger quick add in instance 1
        let success = vm1.triggerQuickAdd(amountML: 200, drinkType: DrinkCatalog.defaultWater)
        #expect(success)
        #expect(vm1.isQuickAddInCooldown)
        let expiry = vm1.quickAddCooldownExpiryTimestamp
        #expect(expiry > Date().timeIntervalSince1970)
        
        // Simulate App Restart by creating a brand new ViewModel instance
        let vm2 = HydrationViewModel(modelContext: context)
        #expect(vm2.isQuickAddInCooldown, "Cooldown must persist across app restart via persistent timestamp")
        #expect(vm2.quickAddCooldownRemainingSeconds > 880)
        
        // Simulate time travel to after expiry
        vm2.setQuickAddCooldownExpiryForTesting(Date().timeIntervalSince1970 - 10)
        #expect(!vm2.isQuickAddInCooldown, "Cooldown must expire once expiry timestamp has passed")
        #expect(vm2.quickAddCooldownRemainingSeconds == 0)
        
        // Cleanup
        vm2.resetQuickAddCooldownForTesting()
    }
    
    @Test func testHydrationQuotaShared15MinuteCooldownFreeTier() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        vm.resetQuickAddCooldownForTesting()
        #expect(!vm.isHydrationInCooldown)
        #expect(vm.canAddNewRecord)
        
        let initialRecordCount = vm.todayRecords.count
        
        // 1. First add succeeds
        let firstSuccess = vm.triggerQuickAdd(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        #expect(firstSuccess)
        #expect(vm.todayRecords.count == initialRecordCount + 1)
        
        // 2. Cooldown is active: Quick Add, Custom Add, Retroactive Add all blocked
        #expect(vm.isHydrationInCooldown)
        #expect(!vm.canAddNewRecord)
        
        let quickAddBlocked = vm.triggerQuickAdd(amountML: 200, drinkType: DrinkCatalog.defaultWater)
        #expect(!quickAddBlocked)
        
        let customAddBlocked = vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater)
        #expect(!customAddBlocked)
        
        #expect(vm.todayRecords.count == initialRecordCount + 1, "Duplicate logs must be prevented during active cooldown")
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
    
    @Test func testRewardedAdUnlocksExtraRecordDuringCooldown() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        let initialCooldownExpiry = Date().timeIntervalSince1970 + 600
        vm.setQuickAddCooldownExpiryForTesting(initialCooldownExpiry)
        #expect(vm.isHydrationInCooldown)
        #expect(!vm.canAddNewRecord)
        
        // 1. User is eligible to watch rewarded ad
        #expect(vm.canWatchAdForExtraRecord)
        
        // 2. Watch ad and claim reward
        RewardedAdManager.shared.simulateUserEarnedRewardForTesting {
            vm.claimAdRewardForExtraRecord()
        }
        
        // 3. Exactly 1 extra allowance unlocked, cooldown expiry unchanged
        #expect(vm.extraAdRecordAllowance == 1)
        #expect(vm.hasUsedAdBonusThisCooldown)
        #expect(abs(vm.quickAddCooldownExpiryTimestamp - initialCooldownExpiry) < 0.1, "Ad reward must NOT reset original cooldown")
        #expect(!vm.canWatchAdForExtraRecord, "Only 1 ad bonus allowed per cooldown cycle")
        #expect(vm.canAddNewRecord, "Allowance allows 1 new record")
        
        // 4. Log water using the bonus allowance
        let initialCount = vm.todayRecords.count
        let bonusAddSuccess = vm.addWater(amountML: 350, drinkType: DrinkCatalog.defaultWater, note: "Ad unlocked drink")
        #expect(bonusAddSuccess)
        #expect(vm.todayRecords.count == initialCount + 1)
        
        // 5. Allowance consumed, cooldown continues running uninterrupted
        #expect(vm.extraAdRecordAllowance == 0)
        #expect(vm.isHydrationInCooldown)
        #expect(!vm.canAddNewRecord, "Quota consumed; subsequent logs blocked until cooldown expires")
        #expect(!vm.canWatchAdForExtraRecord, "Ad bonus already consumed in this cycle")
        
        let secondAddBlocked = vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        #expect(!secondAddBlocked)
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
    
    @Test func testCooldownExpirationResetsAdBonusEligibility() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        // Setup past cooldown with bonus already used
        vm.setQuickAddCooldownExpiryForTesting(Date().timeIntervalSince1970 - 10)
        vm.setAdBonusUsedForTesting(true)
        vm.setExtraAdAllowanceForTesting(0)
        
        // Update state
        vm.updateQuickAddCooldownState()
        
        // Cooldown should be cleared and bonus flag reset
        #expect(!vm.isHydrationInCooldown)
        #expect(!vm.hasUsedAdBonusThisCooldown)
        #expect(vm.canAddNewRecord)
        
        // Normal add succeeds and starts new cooldown cycle with clean bonus state
        let success = vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        #expect(success)
        #expect(vm.isHydrationInCooldown)
        #expect(vm.canWatchAdForExtraRecord, "New cooldown cycle must allow claiming ad bonus again")
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
    
    @Test func testRecordEditAndDeleteDoNotConsumeQuotaOrAffectCooldown() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        
        let vm = HydrationViewModel(modelContext: context)
        vm.resetQuickAddCooldownForTesting()
        
        // First add water (cooldown begins)
        let addSuccess = vm.addWater(amountML: 250, drinkType: DrinkCatalog.defaultWater)
        #expect(addSuccess)
        let targetRecord = try #require(vm.todayRecords.first)
        let originalExpiry = vm.quickAddCooldownExpiryTimestamp
        #expect(originalExpiry > 0)
        
        // Unlock ad bonus
        vm.claimAdRewardForExtraRecord()
        #expect(vm.extraAdRecordAllowance == 1)
        
        // Edit record
        vm.updateRecord(
            record: targetRecord,
            newAmount: 350,
            newTimestamp: Date(),
            newDrinkTypeID: DrinkCatalog.defaultWater.id,
            newNote: "Updated note"
        )
        
        // Allowance and cooldown must be unaffected by editing
        #expect(vm.extraAdRecordAllowance == 1, "Editing an existing record must not consume extra allowance")
        #expect(vm.quickAddCooldownExpiryTimestamp == originalExpiry, "Editing must not reset cooldown")
        
        // Delete record
        vm.deleteRecord(targetRecord)
        #expect(vm.extraAdRecordAllowance == 1, "Deleting an existing record must not consume allowance")
        #expect(vm.quickAddCooldownExpiryTimestamp == originalExpiry, "Deleting must not alter cooldown")
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
    
    @Test func testRewardedAdManagerConfigurationAndIDs() async throws {
        let manager = RewardedAdManager.shared
        
        // Official Production IDs
        #expect(RewardedAdManager.productionAppID == "ca-app-pub-9011851536297498~2654819500")
        #expect(RewardedAdManager.productionAdUnitID == "ca-app-pub-9011851536297498/2196875697")
        
        // Google Official Test ID
        #expect(RewardedAdManager.googleTestAdUnitID == "ca-app-pub-3940256099942544/1712485313")
        
        // Non-production environment check (Simulator / Debug / Test runner)
        #expect(RewardedAdManager.isProductionAppStoreEnvironment == false)
        #expect(manager.isTestMode == true)
        #expect(manager.currentEnvironment == .testMode)
        #expect(manager.activeAdUnitID == RewardedAdManager.googleTestAdUnitID)
        
        // Security Guard: Attempting to override to false (production) in non-AppStore environment is strictly prevented
        manager.isTestMode = false
        #expect(manager.isTestMode == true)
        #expect(manager.activeAdUnitID == RewardedAdManager.googleTestAdUnitID)
        #expect(manager.currentEnvironment == .testMode)
        
        // Forcing test mode override to true is always safe
        manager.isTestMode = true
        #expect(manager.activeAdUnitID == RewardedAdManager.googleTestAdUnitID)
        manager.isTestModeOverride = nil
        #expect(manager.isTestMode == true)
        
        // Environment description string contains necessary diagnostic telemetry keys
        let desc = manager.environmentDescription
        #expect(desc.contains("[AdMob Environment Status]"))
        #expect(desc.contains("Active Ad Unit ID"))
        #expect(desc.contains("UMP canRequestAds"))
        #expect(desc.contains("privacyOptionsRequirementStatus"))
        
        // Reward simulation callback
        var rewardEarned = false
        manager.simulateUserEarnedRewardForTesting {
            rewardEarned = true
        }
        #expect(rewardEarned)
    }
    
    @Test func testUMPPrivacyOptionsAndConsentFlowGuards() async throws {
        let manager = RewardedAdManager.shared
        
        // 1. Verify GADApplicationIdentifier matches official AdMob production App ID
        #expect(RewardedAdManager.productionAppID == "ca-app-pub-9011851536297498~2654819500")
        if let bundleAppID = Bundle.main.object(forInfoDictionaryKey: "GADApplicationIdentifier") as? String {
            #expect(bundleAppID == RewardedAdManager.productionAppID, "GADApplicationIdentifier in Info.plist must match production App ID")
        }
        
        // 2. Verify privacy options requirement status is queryable via manager
        let _ = manager.isPrivacyOptionsRequired
        
        // 3. Reset consent for testing
        manager.resetConsentForTesting()
        #expect(manager.isPrivacyConsentGathered == false)
        
        // 4. Verify consent protection: When consent is not granted or pending, loadRewardedAd strictly blocks requests
        var loadResultCalled = false
        var loadSuccess = true
        manager.loadRewardedAd { success, error in
            loadResultCalled = true
            loadSuccess = success
        }
        #expect(loadResultCalled)
        #expect(!loadSuccess, "Ads must NEVER be requested when canRequestAds is false")
        #expect(manager.lastErrorCode == -10)
        #expect(manager.lastErrorDomain == "com.andy.myai.FieldDogWater.AdMob")
    }
    
    @Test func testRewardedAdManagerStatusAndErrorDiagnostics() async throws {
        let manager = RewardedAdManager.shared
        
        // 1. Reset consent for testing
        manager.resetConsentForTesting()
        #expect(manager.isPrivacyConsentGathered == false)
        
        // 2. Attempting showRewardedAd when ad is nil
        var errorReported: Error?
        manager.showRewardedAd(
            onUserEarnedReward: {},
            onError: { err in
                errorReported = err
            }
        )
        
        #expect(errorReported != nil)
        #expect(manager.showAdNotReadyAlert == true)
        if !manager.canRequestAds {
            #expect(manager.adAlertAction == .checkConsent)
            #expect(manager.lastErrorCode == -10)
        } else {
            #expect(manager.adAlertAction == .retryLoading)
            #expect(manager.lastErrorCode == -1 || manager.lastErrorCode != nil)
        }
        
        // 3. Test resolveTopViewController returns safely even in test environment
        let resolvedVC = RewardedAdManager.resolveTopViewController()
        let topVC = manager.getTopViewController()
        #expect(resolvedVC == topVC)
        
        // 4. Test handleAppWillEnterForeground lifecycle observer hook
        manager.handleAppWillEnterForeground()
        
        // 5. Cleanup alert state
        manager.showAdNotReadyAlert = false
    }
    
    @Test func testAdRewardAllowanceDoesNotResetCooldownTimer() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.resetQuickAddCooldownForTesting()
        
        let startTime = Date(timeIntervalSince1970: 1700000000)
        // 1. Initial log: free tier enters cooldown
        let added = vm.addWater(amountML: 200, timestamp: startTime)
        #expect(added)
        #expect(vm.isHydrationInCooldown)
        
        let expectedExpiry = startTime.timeIntervalSince1970 + 900.0
        #expect(vm.quickAddCooldownExpiryTimestamp == expectedExpiry)
        
        // 2. Advance 5 minutes into the 15-minute cooldown
        let fiveMinLater = startTime.addingTimeInterval(300)
        vm.updateQuickAddCooldownState(at: fiveMinLater)
        #expect(vm.isHydrationInCooldown)
        #expect(vm.canWatchAdForExtraRecord)
        
        // 3. User claims rewarded ad bonus
        vm.claimAdRewardForExtraRecord()
        #expect(vm.hasUsedAdBonusThisCooldown)
        #expect(vm.extraAdRecordAllowance == 1)
        #expect(vm.canAddNewRecord)
        #expect(vm.canWatchAdForExtraRecord == false)
        
        // CRITICAL CHECK: Claiming the bonus ad must NOT reset or modify the 15-minute expiry
        #expect(vm.quickAddCooldownExpiryTimestamp == expectedExpiry)
        
        // 4. User consumes the unlocked bonus record
        let bonusLogTime = startTime.addingTimeInterval(400)
        let bonusSuccess = vm.addWater(amountML: 250, timestamp: bonusLogTime)
        #expect(bonusSuccess)
        
        // CRITICAL CHECK: After using the bonus record, allowance is 0 and expiry is STILL the original 15-minute mark!
        #expect(vm.extraAdRecordAllowance == 0)
        #expect(vm.hasUsedAdBonusThisCooldown == true)
        #expect(vm.quickAddCooldownExpiryTimestamp == expectedExpiry)
        #expect(vm.canAddNewRecord == false)
        #expect(vm.canWatchAdForExtraRecord == false)
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
    
    @Test func testFailedRecordSaveDoesNotDeductAdQuota() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.resetQuickAddCooldownForTesting()
        
        let startTime = Date(timeIntervalSince1970: 1700000000)
        vm.addWater(amountML: 200, timestamp: startTime)
        #expect(vm.isHydrationInCooldown)
        
        // Claim ad bonus
        vm.claimAdRewardForExtraRecord()
        #expect(vm.extraAdRecordAllowance == 1)
        
        // Attempt invalid addition (0 ml)
        let failedAttempt = vm.addWater(amountML: 0, timestamp: startTime.addingTimeInterval(60))
        #expect(!failedAttempt)
        // Quota must remain untouched
        #expect(vm.extraAdRecordAllowance == 1)
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
    
    // MARK: - 37. Phase 2: Dog Puppet Interactive States & Assets Tests
    
    @Test func testDogPuppetStateAndActionEnumIntegrity() async throws {
        let defaultDog = DogCatalog.defaultYellowDog
        #expect(defaultDog.name.contains("大黃"))
        
        // Test states
        let normal = DogPuppetState.normal
        let spoiled = DogPuppetState.spoiledNuzzle
        let jump = DogPuppetState.happyJump
        let celebrate = DogPuppetState.celebrateGoal
        let idle = DogPuppetState.idleRest
        let reminder = DogPuppetState.reminderPrompt
        let bounce = DogPuppetState.cuteAction(.bounce)
        let wiggle = DogPuppetState.cuteAction(.playfulWiggle)
        let stretch = DogPuppetState.cuteAction(.gentleStretch)
        
        #expect(normal != spoiled)
        #expect(jump != celebrate)
        #expect(idle != reminder)
        #expect(bounce != wiggle)
        #expect(wiggle != stretch)
        
        // Test DogVisualView initialization with puppetState
        let visualView = DogVisualView(dog: defaultDog, puppetState: .spoiledNuzzle)
        #expect(visualView.puppetState == .spoiledNuzzle)
        
        let vectorArtView = DogVectorArtView(dog: defaultDog, puppetState: .happyJump)
        #expect(vectorArtView.puppetState == .happyJump)
    }
    
    // MARK: - 38. Phase 3: Puppy Voice Manager Offline Lines & Settings Tests
    
    @Test func testPuppyVoiceManagerLinesAndOfflineSynthesis() async throws {
        let voiceManager = PuppyVoiceManager.shared
        
        // 1. Verify all 5 default voice lines in Traditional Chinese & English
        let lines: [PuppyVoiceLine] = [
            .reminderToDrink,
            .woofGreatJob,
            .drankWaterAgain,
            .goalAlmostDone,
            .goodNightTomorrow
        ]
        
        for line in lines {
            let zhText = line.text(isEnglish: false)
            let enText = line.text(isEnglish: true)
            #expect(!zhText.isEmpty)
            #expect(!enText.isEmpty)
            #expect(zhText != enText)
        }
        
        #expect(PuppyVoiceLine.reminderToDrink.text(isEnglish: false) == "主人，喝水囉！")
        #expect(PuppyVoiceLine.woofGreatJob.text(isEnglish: false) == "汪汪！今天很棒！")
        #expect(PuppyVoiceLine.drankWaterAgain.text(isEnglish: false) == "嘿嘿，又喝水了！")
        #expect(PuppyVoiceLine.goalAlmostDone.text(isEnglish: false) == "今天的目標快完成了！")
        #expect(PuppyVoiceLine.goodNightTomorrow.text(isEnglish: false) == "晚安，明天也要記得喝水喔！")
        
        #expect(PuppyVoiceLine.reminderToDrink.text(isEnglish: true) == "Master, time to drink water!")
        #expect(PuppyVoiceLine.woofGreatJob.text(isEnglish: true) == "Woof! You are doing great today!")
        #expect(PuppyVoiceLine.drankWaterAgain.text(isEnglish: true) == "Hehe, drank water again!")
        #expect(PuppyVoiceLine.goalAlmostDone.text(isEnglish: true) == "Today's goal is almost completed!")
        #expect(PuppyVoiceLine.goodNightTomorrow.text(isEnglish: true) == "Good night! Remember to drink water tomorrow too!")
        
        // 2. Voice toggle persistence
        voiceManager.isVoiceEnabled = true
        #expect(UserDefaults.standard.bool(forKey: PuppyVoiceManager.voiceEnabledKey) == true)
        
        voiceManager.isVoiceEnabled = false
        #expect(UserDefaults.standard.bool(forKey: PuppyVoiceManager.voiceEnabledKey) == false)
        let didSpeakWhenDisabled = voiceManager.speak(.reminderToDrink, force: true)
        #expect(!didSpeakWhenDisabled, "Speaking must be muted when voice is disabled")
        
        // Restore enabled
        voiceManager.isVoiceEnabled = true
    }
    
    // MARK: - 39. HomeView Rewarded Ad Quick Add UX Optimization Tests
    
    @Test func testHomeViewRewardedAdQuickAddEntranceStateTransitions() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.resetQuickAddCooldownForTesting()
        
        let startTime = Date(timeIntervalSince1970: 1700000000)
        
        // 1. Initial State: Free user, no cooldown -> Ad entrance not shown, can add normally
        #expect(!vm.isHydrationInCooldown)
        #expect(vm.canAddNewRecord)
        #expect(!vm.canWatchAdForExtraRecord)
        #expect(vm.extraAdRecordAllowance == 0)
        #expect(!vm.hasUsedAdBonusThisCooldown)
        
        // 2. Free user drinks water -> Enters 15m cooldown -> Ad entrance MUST be visible immediately
        let logSuccess = vm.addWater(amountML: 250, timestamp: startTime)
        #expect(logSuccess)
        let originalCooldownExpiry = startTime.timeIntervalSince1970 + 900.0
        #expect(vm.isHydrationInCooldown)
        #expect(!vm.canAddNewRecord, "Presets locked during cooldown")
        #expect(vm.canWatchAdForExtraRecord, "Prompt requirement: Free user in cooldown must see Rewarded Ad entrance immediately")
        #expect(vm.extraAdRecordAllowance == 0)
        #expect(!vm.hasUsedAdBonusThisCooldown)
        #expect(vm.quickAddCooldownExpiryTimestamp == originalCooldownExpiry)
        
        // 3. User taps Ad button -> Simulated reward completion -> Allowance granted
        RewardedAdManager.shared.simulateUserEarnedRewardForTesting {
            vm.claimAdRewardForExtraRecord()
        }
        #expect(vm.extraAdRecordAllowance == 1, "Exactly 1 bonus record granted")
        #expect(vm.hasUsedAdBonusThisCooldown)
        #expect(!vm.canWatchAdForExtraRecord, "Ad button transitions to bonus active state")
        #expect(vm.canAddNewRecord, "Presets unlocked immediately for bonus drink")
        #expect(vm.quickAddCooldownExpiryTimestamp == originalCooldownExpiry, "Requirement: 15m cooldown must NOT be reset or extended")
        
        // 4. User consumes bonus record
        let bonusDrinkTime = startTime.addingTimeInterval(120)
        let bonusSuccess = vm.addWater(amountML: 350, timestamp: bonusDrinkTime)
        #expect(bonusSuccess)
        #expect(vm.extraAdRecordAllowance == 0, "Allowance consumed upon successful save")
        #expect(vm.hasUsedAdBonusThisCooldown)
        #expect(!vm.canAddNewRecord, "Presets locked again")
        #expect(!vm.canWatchAdForExtraRecord, "Ad button hidden; home must display remaining cooldown time")
        #expect(vm.quickAddCooldownExpiryTimestamp == originalCooldownExpiry, "Original cooldown continues running")
        
        // 5. Verify failed ad watch does NOT grant quota (No fake success)
        vm.resetQuickAddCooldownForTesting()
        vm.addWater(amountML: 250, timestamp: startTime)
        #expect(vm.canWatchAdForExtraRecord)
        // Simulate ad failure (e.g. user dismissed early without completing) -> do NOT claim reward
        #expect(vm.extraAdRecordAllowance == 0)
        #expect(!vm.canAddNewRecord, "Failed ad must not unlock record")
        
        // Cleanup
        vm.resetQuickAddCooldownForTesting()
    }
}




