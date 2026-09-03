//
//  HydrationViewModel.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import SwiftData
import Combine

@MainActor
public final class HydrationViewModel: ObservableObject {
    @Published public var userProfile: UserProfile?
    @Published public var todayRecords: [WaterRecord] = []
    @Published public var allRecords: [WaterRecord] = []
    @Published public var customDrinks: [CustomDrink] = []
    @Published public var unlockedAchievements: [UserAchievement] = []
    @Published public var challengeProgressList: [UserChallengeProgress] = []
    
    @Published public var showAddSuccessAnimation: Bool = false
    @Published public var lastAddedAmount: Double = 0.0
    @Published public var lastFeedbackDialogue: String = ""
    @Published public var showCelebrationModal: Bool = false
    @Published public var showPaywallSheet: Bool = false
    
    public var modelContext: ModelContext?
    
    private var cancellables = Set<AnyCancellable>()
    
    public init(modelContext: ModelContext? = nil) {
        self.modelContext = modelContext
        if let context = modelContext {
            fetchOrCreateUserProfile(context: context)
            fetchAllData(context: context)
        }
        
        // Listen to Watch water additions
        WatchConnectivityManager.shared.onWaterAddedFromWatch = { [weak self] amount, drinkTypeID in
            Task { @MainActor in
                let drink = self?.drink(for: drinkTypeID) ?? DrinkCatalog.drink(for: drinkTypeID)
                self?.addWater(amountML: amount, drinkType: drink)
            }
        }
        
        // Listen to StoreKit premium changes to trigger UI re-renders
        StoreKitManager.shared.$isPremiumUnlocked
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isUnlocked in
                print("[StoreKit DEBUG] HydrationViewModel observed isPremiumUnlocked=\(isUnlocked). Triggering objectWillChange.")
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    public func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        fetchOrCreateUserProfile(context: context)
        fetchAllData(context: context)
    }
    
    public func fetchOrCreateUserProfile(context: ModelContext) {
        let descriptor = FetchDescriptor<UserProfile>()
        do {
            let profiles = try context.fetch(descriptor)
            if let existing = profiles.first {
                if CommandLine.arguments.contains("-ResetOnboarding") {
                    existing.onboardingCompleted = false
                    try? context.save()
                }
                self.userProfile = existing
            } else {
                let newProfile = UserProfile(
                    dailyGoalML: 2000.0,
                    dogID: DogCatalog.defaultYellowDog.id,
                    fieldID: FieldCatalog.defaultField.id,
                    notificationsEnabled: true,
                    onboardingCompleted: false,
                    weightKg: 60.0,
                    weightUnitRaw: WeightUnit.defaultUnit.rawValue,
                    biologicalSexRaw: nil,
                    activityLevel: "moderate",
                    volumeUnitRaw: VolumeUnit.defaultUnit.rawValue
                )
                context.insert(newProfile)
                try? context.save()
                self.userProfile = newProfile
            }
        } catch {
            print("Failed to fetch UserProfile: \(error)")
        }
    }
    
    public func fetchAllData(context: ModelContext) {
        // Fetch all water records sorted by timestamp descending
        let recordDescriptor = FetchDescriptor<WaterRecord>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        do {
            let records = try context.fetch(recordDescriptor)
            self.allRecords = records
            filterTodayRecords(records: records)
            refreshStreaks()
        } catch {
            print("Failed to fetch WaterRecords: \(error)")
        }
        
        // Fetch custom drinks
        let drinkDescriptor = FetchDescriptor<CustomDrink>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )
        do {
            self.customDrinks = try context.fetch(drinkDescriptor)
        } catch {
            print("Failed to fetch CustomDrinks: \(error)")
        }
        
        // Fetch achievements
        let achDescriptor = FetchDescriptor<UserAchievement>()
        do {
            self.unlockedAchievements = try context.fetch(achDescriptor)
        } catch {
            print("Failed to fetch UserAchievements: \(error)")
        }
        
        // Fetch challenge progresses
        let chalDescriptor = FetchDescriptor<UserChallengeProgress>()
        do {
            self.challengeProgressList = try context.fetch(chalDescriptor)
        } catch {
            print("Failed to fetch UserChallengeProgress: \(error)")
        }
        
        syncWithWatch()
    }
    
    public func filterTodayRecords(records: [WaterRecord]) {
        let calendar = Calendar.current
        let today = Date()
        self.todayRecords = records.filter {
            calendar.isDate($0.timestamp, inSameDayAs: today)
        }
    }
    
    // MARK: - Computed Properties
    
    public var dailyGoalML: Double {
        userProfile?.dailyGoalML ?? 2000.0
    }
    
    public var todayTotalIntakeML: Double {
        todayRecords.reduce(0.0) { $0 + $1.amountML }
    }
    
    public var todayEffectiveHydrationML: Double {
        todayRecords.reduce(0.0) { $0 + $1.hydrationAmountML }
    }
    
    public var progress: Double {
        guard dailyGoalML > 0 else { return 0.0 }
        return todayEffectiveHydrationML / dailyGoalML
    }
    
    public var progressPercentageInt: Int {
        Int((progress * 100).rounded())
    }
    
    public var currentDog: Dog {
        DogCatalog.dog(for: userProfile?.dogID)
    }
    
    public var currentDogMood: DogMood {
        DogMood.from(progress: progress)
    }
    
    public var currentField: FieldScene {
        FieldCatalog.field(for: userProfile?.fieldID)
    }
    
    public var currentFieldStage: FieldStage {
        FieldStage.from(progress: progress)
    }
    
    public var currentStreak: Int {
        userProfile?.currentStreak ?? 0
    }
    
    public var longestStreak: Int {
        userProfile?.longestStreak ?? 0
    }
    
    public var unlockedDogsCount: Int {
        if StoreKitManager.shared.isPremiumUnlocked {
            return DogCatalog.allDogs.count
        }
        return DogCatalog.freeDogs.count
    }
    
    public var totalDogsCount: Int {
        DogCatalog.allDogs.count
    }
    
    // MARK: - Unit & Personalization Accessors
    
    public var volumeUnit: VolumeUnit {
        get { userProfile?.volumeUnit ?? VolumeUnit.defaultUnit }
        set {
            guard let context = modelContext, let profile = userProfile else { return }
            profile.volumeUnit = newValue
            try? context.save()
            self.objectWillChange.send()
        }
    }
    
    public var weightUnit: WeightUnit {
        get { userProfile?.weightUnit ?? WeightUnit.defaultUnit }
        set {
            guard let context = modelContext, let profile = userProfile else { return }
            profile.weightUnit = newValue
            try? context.save()
            self.objectWillChange.send()
        }
    }
    
    public var weightKg: Double {
        get { userProfile?.weightKg ?? 60.0 }
        set {
            guard let context = modelContext, let profile = userProfile else { return }
            profile.weightKg = newValue
            try? context.save()
            self.objectWillChange.send()
        }
    }
    
    public var activityLevel: ActivityLevel {
        get { userProfile?.activityLevelEnum ?? .moderate }
        set {
            guard let context = modelContext, let profile = userProfile else { return }
            profile.activityLevelEnum = newValue
            try? context.save()
            self.objectWillChange.send()
        }
    }
    
    public var biologicalSex: BiologicalSex {
        get { userProfile?.biologicalSex ?? .unspecified }
        set {
            guard let context = modelContext, let profile = userProfile else { return }
            profile.biologicalSex = newValue
            try? context.save()
            self.objectWillChange.send()
        }
    }
    
    public func updateVolumeUnit(_ unit: VolumeUnit) {
        self.volumeUnit = unit
    }
    
    public func updateWeight(value: Double, unit: WeightUnit) {
        self.weightUnit = unit
        self.weightKg = unit.toKg(value)
    }
    
    public func formatVolume(ml: Double, includeUnit: Bool = true, fractionDigits: Int = 0) -> String {
        volumeUnit.format(ml: ml, includeUnit: includeUnit, fractionDigits: fractionDigits)
    }
    
    public func formatVolumeNumber(ml: Double, fractionDigits: Int = 0) -> String {
        volumeUnit.format(ml: ml, includeUnit: false, fractionDigits: fractionDigits)
    }
    
    public func recalculateRecommendedGoal() -> Double {
        HydrationCalculator.estimateDailyGoal(weightKg: weightKg, activity: activityLevel)
    }
    
    // MARK: - Date Query Helpers & Retroactive Checks
    
    public func isDateRetroactive(_ date: Date) -> Bool {
        EntitlementService.shared.isDateRetroactive(date)
    }
    
    public func canPerformRetroactiveLog(for date: Date) -> Bool {
        EntitlementService.shared.canPerformRetroactiveLog(for: date, userProfile: userProfile)
    }
    
    public func remainingFreeRetroactiveLogs(for month: Date = Date()) -> Int {
        EntitlementService.shared.remainingFreeRetroactiveLogs(for: month, userProfile: userProfile)
    }
    
    public func records(for date: Date) -> [WaterRecord] {
        let calendar = Calendar.current
        return allRecords.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
            .sorted(by: { $0.timestamp > $1.timestamp })
    }
    
    public func effectiveHydration(for date: Date) -> Double {
        records(for: date).reduce(0.0) { $0 + $1.hydrationAmountML }
    }
    
    public func totalIntake(for date: Date) -> Double {
        records(for: date).reduce(0.0) { $0 + $1.amountML }
    }
    
    public func isGoalReached(for date: Date) -> Bool {
        guard dailyGoalML > 0 else { return false }
        return effectiveHydration(for: date) >= dailyGoalML
    }
    
    // MARK: - Drink Resolution Helpers
    
    public func drink(for id: String?) -> DrinkType {
        guard let id = id else { return DrinkCatalog.defaultWater }
        if let custom = customDrinks.first(where: { $0.id == id }) {
            return DrinkType(
                id: custom.id,
                name: custom.name,
                englishName: custom.name,
                icon: custom.icon,
                category: .custom,
                hydrationCoefficient: custom.hydrationFactor,
                premiumRequired: false,
                colorHex: "AB47BC",
                description: LocaleHelper.isEnglish ? "Custom Drink" : "自訂專屬飲品",
                englishDescription: "Custom Drink"
            )
        }
        return DrinkCatalog.drink(for: id)
    }
    
    public func drink(for record: WaterRecord) -> DrinkType {
        if let name = record.drinkName, !name.isEmpty {
            let icon = record.drinkIcon ?? "cup.and.saucer.fill"
            let factor = record.hydrationFactor ?? (record.amountML > 0 ? (record.hydrationAmountML / record.amountML) : 1.0)
            return DrinkType(
                id: record.drinkTypeID ?? UUID().uuidString,
                name: name,
                englishName: name,
                icon: icon,
                category: .custom,
                hydrationCoefficient: factor,
                premiumRequired: false,
                colorHex: "AB47BC",
                description: LocaleHelper.isEnglish ? "Custom Drink" : "自訂專屬飲品",
                englishDescription: "Custom Drink"
            )
        }
        return drink(for: record.drinkTypeID)
    }
    
    // MARK: - Hydration Actions
    
    @discardableResult
    public func addWater(
        amountML: Double,
        drinkType: DrinkType? = nil,
        customDrink: CustomDrink? = nil,
        note: String? = nil,
        timestamp: Date = Date()
    ) -> Bool {
        guard let context = modelContext, amountML > 0 else { return false }
        
        let isRetroactive = isDateRetroactive(timestamp)
        if isRetroactive && !canPerformRetroactiveLog(for: timestamp) {
            AppHaptics.warning()
            showPaywallSheet = true
            return false
        }
        
        let drink: DrinkType
        if let custom = customDrink {
            drink = DrinkType(
                id: custom.id,
                name: custom.name,
                englishName: custom.name,
                icon: custom.icon,
                category: .custom,
                hydrationCoefficient: custom.hydrationFactor,
                premiumRequired: false,
                colorHex: "AB47BC",
                description: LocaleHelper.isEnglish ? "Custom Drink" : "自訂專屬飲品",
                englishDescription: "Custom Drink"
            )
        } else {
            drink = drinkType ?? DrinkCatalog.defaultWater
        }
        
        let factor = drink.hydrationCoefficient
        let effectiveML = amountML * factor
        
        let isCustom = customDrink != nil || drink.category == .custom || !DrinkCatalog.allDrinks.contains { $0.id == drink.id }
        let recordDrinkName = isCustom ? drink.displayName : nil
        let recordDrinkIcon = isCustom ? drink.icon : nil
        
        let record = WaterRecord(
            amountML: amountML,
            timestamp: timestamp,
            drinkTypeID: drink.id,
            hydrationAmountML: effectiveML,
            note: note,
            drinkName: recordDrinkName,
            drinkIcon: recordDrinkIcon,
            hydrationFactor: factor
        )
        
        context.insert(record)
        
        if isRetroactive {
            EntitlementService.shared.recordRetroactiveLogUsed(on: Date(), userProfile: userProfile)
        }
        
        try? context.save()
        
        // Dynamic puppy feedback dialogue
        let newProgress = (todayEffectiveHydrationML + effectiveML) / dailyGoalML
        if LocaleHelper.isEnglish {
            if newProgress >= 1.0 {
                lastFeedbackDialogue = "Awesome! Puppy is fully hydrated and full of energy! 🐶💧"
            } else if newProgress >= 0.8 {
                lastFeedbackDialogue = "Almost there! Keep going to reach today's goal! ✨"
            } else if newProgress >= 0.4 {
                lastFeedbackDialogue = "The field is growing a little more 🌱"
            } else {
                lastFeedbackDialogue = "Woof! Great hydration today! 🐾"
            }
        } else {
            if newProgress >= 1.0 {
                lastFeedbackDialogue = String(localized: "dog_feedback_hydrated", defaultValue: "Puppy is fully hydrated and full of energy! 🐶💧")
            } else if newProgress >= 0.8 {
                lastFeedbackDialogue = String(localized: "dog_feedback_almost_there", defaultValue: "Almost reached today goal! Keep it up! ✨")
            } else if newProgress >= 0.4 {
                lastFeedbackDialogue = String(localized: "dog_feedback_field_growing", defaultValue: "The field is growing taller! 🌱")
            } else {
                lastFeedbackDialogue = String(localized: "dog_feedback_great_job", defaultValue: "Woof! Great hydration today! 🐾")
            }
        }
        
        // Haptics & UI Animation
        AppHaptics.waterPoured()
        lastAddedAmount = amountML
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showAddSuccessAnimation = true
        }
        
        // Hide animation after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation {
                self.showAddSuccessAnimation = false
            }
        }
        
        // Refresh state
        fetchAllData(context: context)
        
        // Check goal completion celebration
        if !isRetroactive && progress >= 1.0 && (todayEffectiveHydrationML - effectiveML) < dailyGoalML {
            AppHaptics.goalReached()
            withAnimation(.spring()) {
                showCelebrationModal = true
            }
        }
        
        // Check and award achievements
        checkAchievements()
        return true
    }
    
    @discardableResult
    public func addRecord(
        amountML: Double? = nil,
        volume: Double? = nil,
        drinkType: DrinkType? = nil,
        customDrink: CustomDrink? = nil,
        note: String? = nil,
        timestamp: Date = Date()
    ) -> WaterRecord? {
        let amount = volume ?? amountML ?? 0.0
        guard amount > 0 else { return nil }
        guard addWater(
            amountML: amount,
            drinkType: drinkType,
            customDrink: customDrink,
            note: note,
            timestamp: timestamp
        ) else { return nil }
        
        return todayRecords.first { $0.timestamp == timestamp && $0.amountML == amount } ?? allRecords.first
    }
    
    @discardableResult
    public func addRecord(
        customDrink: CustomDrink,
        volume: Double = 400,
        note: String? = nil,
        timestamp: Date = Date()
    ) -> WaterRecord? {
        addRecord(volume: volume, customDrink: customDrink, note: note, timestamp: timestamp)
    }
    
    @discardableResult
    public func addRecord(
        drinkType: DrinkType,
        volume: Double = 250,
        note: String? = nil,
        timestamp: Date = Date()
    ) -> WaterRecord? {
        addRecord(volume: volume, drinkType: drinkType, note: note, timestamp: timestamp)
    }
    
    public func deleteRecord(_ record: WaterRecord) {
        guard let context = modelContext else { return }
        context.delete(record)
        try? context.save()
        fetchAllData(context: context)
    }
    
    public func updateRecord(
        record: WaterRecord,
        newAmount: Double,
        newTimestamp: Date,
        newDrinkTypeID: String?,
        newNote: String?
    ) {
        guard let context = modelContext else { return }
        let drink = drink(for: newDrinkTypeID)
        let isCustom = drink.category == .custom || !DrinkCatalog.allDrinks.contains { $0.id == drink.id }
        record.amountML = newAmount
        record.timestamp = newTimestamp
        record.drinkTypeID = newDrinkTypeID
        record.drinkName = isCustom ? drink.displayName : nil
        record.drinkIcon = isCustom ? drink.icon : nil
        record.hydrationFactor = drink.hydrationCoefficient
        record.hydrationAmountML = newAmount * drink.hydrationCoefficient
        record.note = newNote
        try? context.save()
        fetchAllData(context: context)
    }
    
    public func updateDailyGoal(_ newGoal: Double) {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.dailyGoalML = max(1000.0, min(5000.0, newGoal))
        try? context.save()
        fetchAllData(context: context)
    }
    
    public func selectDog(_ dogID: String) {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.dogID = dogID
        try? context.save()
        self.userProfile = profile
        syncWithWatch()
    }
    
    public func selectField(_ fieldID: String) {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.fieldID = fieldID
        try? context.save()
        self.userProfile = profile
    }
    
    public func completeOnboarding() {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.onboardingCompleted = true
        try? context.save()
        self.userProfile = profile
    }
    
    public func setNotificationsEnabled(_ enabled: Bool) {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.notificationsEnabled = enabled
        try? context.save()
        self.userProfile = profile
    }
    
    // MARK: - Streaks Calculation
    
    public func refreshStreaks() {
        guard let profile = userProfile else { return }
        let streakResult = StreakManager.calculateStreak(
            records: allRecords,
            dailyGoalML: profile.dailyGoalML
        )
        
        profile.currentStreak = streakResult.currentStreak
        profile.longestStreak = max(profile.longestStreak, streakResult.longestStreak)
        try? modelContext?.save()
    }
    
    // MARK: - Achievements Trigger
    
    public func checkAchievements() {
        guard let context = modelContext else { return }
        let totalLiters = allRecords.reduce(0.0) { $0 + $1.hydrationAmountML } / 1000.0
        let currentStreak = userProfile?.currentStreak ?? 0
        let unlockedIDs = Set(unlockedAchievements.map { $0.achievementID })
        
        for ach in AchievementCatalog.allAchievements {
            guard !unlockedIDs.contains(ach.id) else { continue }
            var shouldUnlock = false
            
            switch ach.metricType {
            case .firstDrink:
                shouldUnlock = !allRecords.isEmpty
            case .firstGoalReached:
                shouldUnlock = progress >= 1.0 || (userProfile?.longestStreak ?? 0) >= 1
            case .streakDays:
                shouldUnlock = currentStreak >= Int(ach.requiredValue)
            case .totalVolumeLiters:
                shouldUnlock = totalLiters >= ach.requiredValue
            case .customDrinksCreated:
                shouldUnlock = !customDrinks.isEmpty
            case .challengesCompleted, .dogsCollected, .fieldsUnlocked:
                break
            }
            
            if shouldUnlock {
                let userAch = UserAchievement(achievementID: ach.id, unlockedAt: Date())
                context.insert(userAch)
                try? context.save()
                self.unlockedAchievements.append(userAch)
            }
        }
    }
    
    // MARK: - Custom Drink Management
    
    public func addCustomDrink(name: String, icon: String, category: String, coefficient: Double) {
        guard let context = modelContext else { return }
        let custom = CustomDrink(
            name: name,
            icon: icon,
            category: category,
            hydrationCoefficient: coefficient
        )
        context.insert(custom)
        try? context.save()
        self.customDrinks.append(custom)
        checkAchievements()
    }
    
    public func deleteCustomDrink(_ drink: CustomDrink) {
        guard let context = modelContext else { return }
        context.delete(drink)
        try? context.save()
        if let idx = customDrinks.firstIndex(where: { $0.id == drink.id }) {
            customDrinks.remove(at: idx)
        }
    }
    
    // MARK: - Data Management & Local Reset
    
    public func resetAllLocalData() {
        guard let context = modelContext else { return }
        
        // Delete all water records
        for record in allRecords {
            context.delete(record)
        }
        
        // Delete all custom drinks
        for custom in customDrinks {
            context.delete(custom)
        }
        
        // Delete all achievements & challenges
        for ach in unlockedAchievements {
            context.delete(ach)
        }
        for chal in challengeProgressList {
            context.delete(chal)
        }
        
        // Reset user profile to defaults
        if let profile = userProfile {
            profile.dailyGoalML = 2000.0
            profile.dogID = DogCatalog.defaultYellowDog.id
            profile.fieldID = FieldCatalog.defaultField.id
            profile.currentStreak = 0
            profile.longestStreak = 0
            profile.weightKg = 60.0
            profile.notificationsEnabled = true
        }
        
        try? context.save()
        fetchAllData(context: context)
    }
    
    // MARK: - Watch Sync
    
    private func syncWithWatch() {
        let watchData = WatchHydrationData(
            todayAmountML: todayEffectiveHydrationML,
            dailyGoalML: dailyGoalML,
            progress: progress,
            dogName: currentDog.displayName,
            dogMoodText: currentDogMood.dialogue,
            lastUpdated: Date()
        )
        WatchConnectivityManager.shared.sendHydrationUpdate(data: watchData)
    }
}
