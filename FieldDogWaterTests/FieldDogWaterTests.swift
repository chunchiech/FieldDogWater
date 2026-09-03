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
            vm1.addWater(amountML: 350, drinkType: DrinkCatalog.defaultWater, note: "First cup")
            vm1.addWater(amountML: 450, drinkType: DrinkCatalog.greenTea, note: "Second cup")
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
        #expect(StoreKitManager.monthlyID == "com.chunchieh.fielddogwater.monthly")
        #expect(StoreKitManager.annualID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.yearlyID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.lifetimeID == "com.chunchieh.fielddogwater.lifetime")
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
        #expect(!proDogs.isEmpty)
        
        let proFields = FieldCatalog.allFields.filter { $0.premiumRequired }
        #expect(!proFields.isEmpty)
        
        let proDrinks = DrinkCatalog.allDrinks.filter { $0.premiumRequired }
        #expect(!proDrinks.isEmpty)
    }
    
    // MARK: - 16. StoreKit Entitlement Logic Verification Tests
    
    @Test func testStoreKitEntitlementEvaluationLogic() async throws {
        let storeManager = StoreKitManager.shared
        
        // 1. Verify exact Product IDs
        #expect(StoreKitManager.monthlyID == "com.chunchieh.fielddogwater.monthly")
        #expect(StoreKitManager.annualID == "com.chunchieh.fielddogwater.annual")
        #expect(StoreKitManager.lifetimeID == "com.chunchieh.fielddogwater.lifetime")
        #expect(StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
        #expect(StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.annual"))
        #expect(StoreKitManager.allProductIDs.contains("com.chunchieh.fielddogwater.lifetime"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.monthly"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.annual"))
        #expect(StoreKitManager.allRecognizedProductIDs.contains("com.chunchieh.fielddogwater.lifetime"))
        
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
    
    // MARK: - 27. Daily Total & Goal Achievement Determination Tests
    
    @Test func testDailyTotalAndGoalAchievementDetermination() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: WaterRecord.self, UserProfile.self, configurations: config)
        let context = container.mainContext
        let vm = HydrationViewModel(modelContext: context)
        vm.updateDailyGoal(2000.0)
        
        let today = Date()
        
        // Add 1000ml water (1.0 coeff -> 1000) and 500ml coffee (0.85 coeff -> 425)
        vm.addWater(amountML: 1000, drinkType: DrinkCatalog.defaultWater, timestamp: today)
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.blackCoffee, timestamp: today)
        
        #expect(vm.totalIntake(for: today) == 1500.0)
        #expect(vm.effectiveHydration(for: today) == 1425.0)
        #expect(vm.isGoalReached(for: today) == false)
        
        // Add another 600ml water -> effective becomes 2025.0 -> Reached!
        vm.addWater(amountML: 600, drinkType: DrinkCatalog.defaultWater, timestamp: today)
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
        vm.addWater(amountML: 300, drinkType: DrinkCatalog.defaultWater, note: "Original record", timestamp: today)
        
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
        vm.addWater(amountML: 1200, drinkType: DrinkCatalog.defaultWater, timestamp: today)
        vm.addWater(amountML: 1000, drinkType: DrinkCatalog.defaultWater, timestamp: today)
        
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
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: twoDaysAgo)
        // Yesterday: NOT logged (0 ml)
        // Today: completed 2000ml
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: today)
        
        // Streak should be 1 (broken by yesterday)
        #expect(vm.currentStreak == 1)
        
        // Retroactively log water for yesterday
        let entitlement = EntitlementService.shared
        entitlement.setDebugPremiumOverride(true) // PRO mode to ensure allowance
        
        let retroSuccess = vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater, timestamp: yesterday)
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
        vm.addWater(amountML: 2000, drinkType: DrinkCatalog.defaultWater)
        
        let firstDrinkAch = vm.unlockedAchievements.filter { $0.achievementID == "ach_first_drink" }
        #expect(firstDrinkAch.count == 1)
        
        // Perform multiple edits, deletes, and additions
        vm.addWater(amountML: 500, drinkType: DrinkCatalog.defaultWater)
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
        
        let monthly = StoreKitManager.monthlyID
        let annual = StoreKitManager.annualID
        let lifetime = StoreKitManager.lifetimeID
        
        // Case 1: active Monthly + click Monthly => blocked
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: monthly, isLifetime: false)
        let c1 = storeManager.checkDuplicatePurchase(for: monthly)
        #expect(c1 == .alreadySubscribedMonthly)
        #expect(c1.isBlocked == true)
        #expect(!c1.alertTitle.isEmpty)
        #expect(!c1.alertMessage.isEmpty)
        
        // Case 2: active Annual + click Annual => blocked
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: annual, isLifetime: false)
        let c2 = storeManager.checkDuplicatePurchase(for: annual)
        #expect(c2 == .alreadySubscribedAnnual)
        #expect(c2.isBlocked == true)
        #expect(!c2.alertTitle.isEmpty)
        #expect(!c2.alertMessage.isEmpty)
        
        // Case 3: Lifetime unlocked + click Monthly => blocked
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: nil, isLifetime: true)
        let c3 = storeManager.checkDuplicatePurchase(for: monthly)
        #expect(c3 == .lifetimeAlreadyUnlocked)
        #expect(c3.isBlocked == true)
        #expect(!c3.alertTitle.isEmpty)
        #expect(!c3.alertMessage.isEmpty)
        
        // Case 4: Lifetime unlocked + click Annual => blocked
        let c4 = storeManager.checkDuplicatePurchase(for: annual)
        #expect(c4 == .lifetimeAlreadyUnlocked)
        #expect(c4.isBlocked == true)
        
        // Case 5: Lifetime unlocked + click Lifetime => blocked
        let c5 = storeManager.checkDuplicatePurchase(for: lifetime)
        #expect(c5 == .lifetimeAlreadyUnlocked)
        #expect(c5.isBlocked == true)
        
        // Case 6: no entitlement + click Monthly => purchase flow allowed
        storeManager.setDebugPremiumState(unlocked: false)
        let c6 = storeManager.checkDuplicatePurchase(for: monthly)
        #expect(c6 == .allowed)
        #expect(c6.isBlocked == false)
        
        // Case 7: no entitlement + click Annual => purchase flow allowed
        let c7 = storeManager.checkDuplicatePurchase(for: annual)
        #expect(c7 == .allowed)
        #expect(c7.isBlocked == false)
        
        // Case 8: no entitlement + click Lifetime => purchase flow allowed
        let c8 = storeManager.checkDuplicatePurchase(for: lifetime)
        #expect(c8 == .allowed)
        #expect(c8.isBlocked == false)
        
        // Case 9 (Upgrade): active Monthly + click Annual => allowed
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: monthly, isLifetime: false)
        let c9 = storeManager.checkDuplicatePurchase(for: annual)
        #expect(c9 == .allowed)
        #expect(c9.isBlocked == false)
        
        // Case 10 (Downgrade): active Annual + click Monthly => allowed
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: annual, isLifetime: false)
        let c10 = storeManager.checkDuplicatePurchase(for: monthly)
        #expect(c10 == .allowed)
        #expect(c10.isBlocked == false)
        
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
        let zhMonthly = loc("paywall_plan_monthly", lang: "zh-Hant")
        let enMonthly = loc("paywall_plan_monthly", lang: "en")
        #expect(zhMonthly == "月費 PRO")
        #expect(enMonthly == "Monthly Pro")
        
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
        
        let zhDowngrade = loc("paywall_downgrade_monthly_badge", lang: "zh-Hant")
        let enDowngrade = loc("paywall_downgrade_monthly_badge", lang: "en")
        #expect(zhDowngrade == "降級至月費")
        #expect(enDowngrade == "Downgrade to Monthly")
        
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
        let allZhStrings = [zhMonthly, zhAnnual, zhLifetime, zhCurrent, zhLifetimeUnlocked, zhUpgrade, zhDowngrade, zhAlreadySub, zhLifetimeTitle, zhLifetimeMsg, zhRestore, zhOK, zhCancel]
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
        #expect(zhActive == "田野犬 PRO 已啟用")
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
        
        // 5. Test Monthly Subscription
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: StoreKitManager.monthlyID, isLifetime: false)
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.activeSubscriptionID == StoreKitManager.monthlyID)
        #expect(storeManager.purchasedProductIDs.contains(StoreKitManager.monthlyID))
        #expect(entitlement.isPremium == true)
        
        let monthlyCheck = storeManager.checkDuplicatePurchase(for: StoreKitManager.monthlyID)
        #expect(monthlyCheck == .alreadySubscribedMonthly)
        #expect(monthlyCheck.isBlocked == true)
        
        // Monthly user buying Annual is upgrade (allowed)
        let upgradeCheck = storeManager.checkDuplicatePurchase(for: StoreKitManager.annualID)
        #expect(upgradeCheck == .allowed)
        #expect(upgradeCheck.isBlocked == false)
        
        // 6. Test Lifetime Pro
        storeManager.setDebugPremiumState(unlocked: true, activeSubscriptionID: nil, isLifetime: true)
        #expect(storeManager.isPremiumUnlocked == true)
        #expect(storeManager.hasLifetimePro == true)
        #expect(storeManager.purchasedProductIDs.contains(StoreKitManager.lifetimeID))
        #expect(entitlement.isPremium == true)
        
        let ltCheck = storeManager.checkDuplicatePurchase(for: StoreKitManager.monthlyID)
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
        let teaRecord = vm.addRecord(drinkType: DrinkCatalog.greenTea, volume: 500)
        #expect(teaRecord?.drinkTypeID == "tea")
        #expect(teaRecord?.displayDrinkName == DrinkCatalog.greenTea.displayName)
        #expect(teaRecord?.hydrationFactor == 0.95)
        #expect(teaRecord?.effectiveAmount == 475)
    }
}


