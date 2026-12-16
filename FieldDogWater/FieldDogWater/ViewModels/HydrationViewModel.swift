//
//  HydrationViewModel.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import SwiftData
import Combine

public enum DogCollectionStatus: String, CaseIterable, Equatable {
    case active
    case away
    case locked
}

public struct AchievementReward: Identifiable, Equatable {
    public let id = UUID()
    public let achievement: Achievement
    public let rewardDog: Dog?
    
    public init(achievement: Achievement, rewardDog: Dog?) {
        self.achievement = achievement
        self.rewardDog = rewardDog
    }
}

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
    @Published public var showEncounterModal: Bool = false
    @Published public var pendingEncounterDog: Dog? = nil
    @Published public var unlockedDogIDs: [String] = [DogCatalog.littleWhiteDog.id]
    @Published public var awayDogIDs: [String] = []
    @Published public var showDogDepartedAlert: Bool = false
    @Published public var recentlyDepartedDog: Dog? = nil
    @Published public var showDogReturnedAlert: Bool = false
    @Published public var recentlyReturnedDog: Dog? = nil
    @Published public var totalGoalDays: Int = 0
    @Published public var dogUnlockProgress: Int = 0
    @Published public var completedAchievementIDs: [String] = []
    @Published public var everUnlockedDogIDs: [String] = [DogCatalog.littleWhiteDog.id]
    @Published public var rewardedAchievementDogIDs: [String] = []
    @Published public var currentAchievementReward: AchievementReward? = nil
    @Published public var showAchievementRewardModal: Bool = false
    public var pendingAchievementRewardsQueue: [AchievementReward] = []
    
    // MARK: - Hydration Quota & Cooldown (Phase 1 & AdMob Rewarded)
    public static let quickAddCooldownDuration: TimeInterval = 15 * 60 // 15 minutes = 900 seconds
    public static let quickAddCooldownExpiryKey = "quick_add_cooldown_expiry_timestamp"
    public static let hasUsedAdBonusKey = "hydration_cooldown_ad_bonus_used"
    public static let extraAdAllowanceKey = "hydration_extra_ad_allowance"
    
    @Published public var isQuickAddInCooldown: Bool = false
    @Published public var isHydrationInCooldown: Bool = false
    @Published public var quickAddCooldownRemainingSeconds: Int = 0
    @Published public var quickAddCooldownProgress: Double = 0.0
    @Published public var hasUsedAdBonusThisCooldown: Bool = false
    @Published public var extraAdRecordAllowance: Int = 0
    private var isQuickAddProcessing: Bool = false
    
    public var lastGoalDate: Date? { userProfile?.lastGoalDate }
    public var lastDogPenaltyDate: Date? { userProfile?.lastDogPenaltyDate }
    public var activeDogsCount: Int {
        if isPro {
            return DogCatalog.ruralDogs.count
        }
        let validIDs = Set(DogCatalog.allDogs.map(\.id))
        let away = Set(awayDogIDs)
        return unlockedDogIDs.filter { validIDs.contains($0) && !away.contains($0) }.count
    }
    
    public func isDogActive(_ dog: Dog) -> Bool {
        if isPro {
            return true
        }
        guard !awayDogIDs.contains(dog.id) else {
            return false
        }
        return isDogUnlocked(dog)
    }
    
    public func isDogAway(_ dog: Dog) -> Bool {
        if isPro {
            return false
        }
        return awayDogIDs.contains(dog.id)
    }
    
    public func dogStatus(for dogID: String) -> DogCollectionStatus {
        let dog = DogCatalog.dog(for: dogID)
        guard isDogUnlocked(dog) else {
            return .locked
        }
        if isPro {
            return .active
        }
        if awayDogIDs.contains(dogID) {
            return .away
        }
        return .active
    }
    
    public var modelContext: ModelContext?
    
    private var cancellables = Set<AnyCancellable>()
    
    public init(modelContext: ModelContext? = nil) {
        self.modelContext = modelContext
        if let context = modelContext {
            fetchOrCreateUserProfile(context: context)
            fetchAllData(context: context)
        }
        
        self.hasUsedAdBonusThisCooldown = UserDefaults.standard.bool(forKey: Self.hasUsedAdBonusKey)
        self.extraAdRecordAllowance = UserDefaults.standard.integer(forKey: Self.extraAdAllowanceKey)
        
        // Listen to Watch water additions
        WatchConnectivityManager.shared.onWaterAddedFromWatch = { [weak self] amount, drinkTypeID in
            Task { @MainActor in
                let drink = self?.drink(for: drinkTypeID) ?? DrinkCatalog.drink(for: drinkTypeID)
                self?.addWater(amountML: amount, drinkType: drink)
            }
        }
        
        // Listen to StoreKit & Entitlement changes to keep all views in sync immediately
        StoreKitManager.shared.$isPremiumUnlocked
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.syncDogUnlockState()
                self.updateQuickAddCooldownState()
                self.objectWillChange.send()
                print("[ANNUAL DEBUG] HydrationViewModel.isPro = \(self.isPro)")
                print("[ANNUAL DEBUG] unlockedRuralDogsCount = \(self.unlockedRuralDogsCount)")
                print("[ANNUAL DEBUG] DogCatalog.ruralDogs.count = \(DogCatalog.ruralDogs.count)")
            }
            .store(in: &cancellables)
            
        NotificationCenter.default.publisher(for: .premiumEntitlementDidChange)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.syncDogUnlockState()
                self.updateQuickAddCooldownState()
                self.objectWillChange.send()
            }
            .store(in: &cancellables)
            
        updateQuickAddCooldownState()
    }
    
    deinit {
        cancellables.removeAll()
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
            if CommandLine.arguments.contains("-ResetForNewUser") {
                for p in profiles {
                    context.delete(p)
                }
                try? context.save()
            } else if let existing = profiles.first {
                if CommandLine.arguments.contains("-ResetOnboarding") {
                    existing.onboardingCompleted = false
                    try? context.save()
                }
                if existing.dogID.isEmpty {
                    existing.dogID = DogCatalog.littleWhiteDog.id
                }
                existing.ensureDefaultDogMigration()
                try? context.save()
                self.userProfile = existing
                syncDogUnlockState()
                return
            }
            
            let newProfile = UserProfile(
                dailyGoalML: 2000.0,
                dogID: DogCatalog.littleWhiteDog.id,
                fieldID: FieldCatalog.defaultField.id,
                notificationsEnabled: true,
                onboardingCompleted: false,
                weightKg: 60.0,
                weightUnitRaw: WeightUnit.defaultUnit.rawValue,
                biologicalSexRaw: nil,
                activityLevel: "moderate",
                volumeUnitRaw: VolumeUnit.defaultUnit.rawValue,
                unlockedDogIDs: [DogCatalog.littleWhiteDog.id],
                totalGoalDays: 0,
                dogUnlockProgress: 0,
                countedGoalDates: [],
                dogUnlockDatesJSON: "{}",
                everUnlockedDogIDs: [DogCatalog.littleWhiteDog.id]
            )
            context.insert(newProfile)
            try? context.save()
            self.userProfile = newProfile
            syncDogUnlockState()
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
        
        if let profile = self.userProfile {
            self.completedAchievementIDs = profile.completedAchievementIDs
            self.everUnlockedDogIDs = profile.everUnlockedDogIDs
            self.rewardedAchievementDogIDs = profile.rewardedAchievementDogIDs
        }
        
        syncDogUnlockState()
        syncWithWatch()
        syncWithWidget()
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
    
    // MARK: - PRO & Dog Entitlement Logic
    
    public var hasPremiumAccess: Bool {
        isPro
    }
    
    public var isPro: Bool {
        StoreKitManager.shared.isPremiumUnlocked || EntitlementService.shared.isPremium
    }
    
    public var unlockedDogsCount: Int {
        DogCatalog.allDogs.filter { isDogUnlocked($0) }.count
    }
    
    public var unlockedRuralDogsCount: Int {
        DogCatalog.ruralDogs.filter { isDogUnlocked($0) }.count
    }
    
    public func meetDate(for dogID: String) -> Date? {
        return userProfile?.unlockDates[dogID]
    }
    
    public func isDogUnlocked(_ dog: Dog) -> Bool {
        // 1. 柯基小福 (Xiao Fu the Corgi): 免費 3D 特別展示犬，獨立於 21 隻田園犬，始終免費可用
        if dog.isSpecialCollection || dog.id == DogCatalog.corgiMiniatureDog.id {
            return true
        }
        
        // 2. 小白 (Little White): 免費玩家預設可用
        if dog.id == DogCatalog.littleWhiteDog.id || dog.unlockedByDefault {
            return true
        }
        
        // 3. PRO 權限 Override (Annual PRO 或 Lifetime PRO):
        // 當 isPro == true 時，立即可使用全部 21 隻田園犬，不需要等待 3 天飲水達標，不需要成就解鎖
        if isPro {
            return true
        }
        
        // 4. Free 進度 (飲水達標 / 成就取得，永久保留於 unlockedDogIDs):
        guard let profile = userProfile else {
            return false
        }
        return profile.unlockedDogIDs.contains(dog.id)
    }
    
    public func isDogUnlocked(dogID: String) -> Bool {
        let dog = DogCatalog.dog(for: dogID)
        return isDogUnlocked(dog)
    }
    
    public var totalDogsCount: Int {
        DogCatalog.allDogs.count
    }
    
    public func dogUnlockIndex(for dogID: String) -> Int {
        guard let profile = userProfile else { return 1 }
        let everUnlocked = profile.everUnlockedDogIDs
        if let idx = everUnlocked.firstIndex(of: dogID) {
            return idx + 1
        }
        if let idx = profile.unlockedDogIDs.firstIndex(of: dogID) {
            return idx + 1
        }
        if let idx = DogCatalog.allDogs.firstIndex(where: { $0.id == dogID }) {
            return idx + 1
        }
        return 1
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
    
    // MARK: - Quick Add & Hydration Quota Cooldown Logic
    
    public var quickAddCooldownExpiryTimestamp: TimeInterval {
        get {
            UserDefaults.standard.double(forKey: Self.quickAddCooldownExpiryKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: Self.quickAddCooldownExpiryKey)
        }
    }
    
    public func updateQuickAddCooldownState(at date: Date = Date()) {
        if isPro {
            if isQuickAddInCooldown { isQuickAddInCooldown = false }
            if isHydrationInCooldown { isHydrationInCooldown = false }
            if quickAddCooldownRemainingSeconds != 0 { quickAddCooldownRemainingSeconds = 0 }
            if quickAddCooldownProgress != 1.0 { quickAddCooldownProgress = 1.0 }
            if quickAddCooldownExpiryTimestamp != 0 || hasUsedAdBonusThisCooldown || extraAdRecordAllowance > 0 {
                quickAddCooldownExpiryTimestamp = 0
                hasUsedAdBonusThisCooldown = false
                extraAdRecordAllowance = 0
                UserDefaults.standard.removeObject(forKey: Self.quickAddCooldownExpiryKey)
                UserDefaults.standard.removeObject(forKey: Self.hasUsedAdBonusKey)
                UserDefaults.standard.removeObject(forKey: Self.extraAdAllowanceKey)
            }
            return
        }
        
        let now = date.timeIntervalSince1970
        let expiry = quickAddCooldownExpiryTimestamp
        let remaining = max(0.0, expiry - now)
        if remaining > 0 {
            let newInCooldown = true
            let newRemaining = Int(ceil(remaining))
            let newProgress = max(0.0, min(1.0, 1.0 - (remaining / Self.quickAddCooldownDuration)))
            
            if isQuickAddInCooldown != newInCooldown { isQuickAddInCooldown = newInCooldown }
            if isHydrationInCooldown != newInCooldown { isHydrationInCooldown = newInCooldown }
            if quickAddCooldownRemainingSeconds != newRemaining { quickAddCooldownRemainingSeconds = newRemaining }
            if abs(quickAddCooldownProgress - newProgress) > 0.001 { quickAddCooldownProgress = newProgress }
        } else {
            if isQuickAddInCooldown { isQuickAddInCooldown = false }
            if isHydrationInCooldown { isHydrationInCooldown = false }
            if quickAddCooldownRemainingSeconds != 0 { quickAddCooldownRemainingSeconds = 0 }
            if quickAddCooldownProgress != 1.0 { quickAddCooldownProgress = 1.0 }
            // Reset ad bonus cycle if cooldown expired
            if hasUsedAdBonusThisCooldown || extraAdRecordAllowance > 0 {
                hasUsedAdBonusThisCooldown = false
                extraAdRecordAllowance = 0
                UserDefaults.standard.set(false, forKey: Self.hasUsedAdBonusKey)
                UserDefaults.standard.set(0, forKey: Self.extraAdAllowanceKey)
            }
        }
    }
    
    public var quickAddCooldownFormatted: String {
        let minutes = quickAddCooldownRemainingSeconds / 60
        let seconds = quickAddCooldownRemainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    /// Indicates whether a new water record can be created (Quick Add, Custom Add, Retroactive Add).
    /// Pure computed property: evaluates cooldown and allowance state without mutating @Published properties during View updates.
    public var canAddNewRecord: Bool {
        if isPro { return true }
        if !isHydrationInCooldown {
            return true
        }
        return extraAdRecordAllowance > 0
    }
    
    /// Indicates whether the user can watch a rewarded ad to unlock 1 extra water record.
    /// Free users only, active during cooldown, maximum 1 claim per cooldown cycle.
    /// Pure computed property: evaluates cooldown and allowance state without mutating @Published properties during View updates.
    public var canWatchAdForExtraRecord: Bool {
        guard !isPro else { return false }
        return isHydrationInCooldown && !hasUsedAdBonusThisCooldown && extraAdRecordAllowance == 0
    }
    
    /// Claim 1 extra record allowance after watching a rewarded ad.
    /// Does not reset the original cooldown timer.
    public func claimAdRewardForExtraRecord(at date: Date? = nil) {
        guard !isPro else { return }
        if let date = date {
            updateQuickAddCooldownState(at: date)
        }
        guard isHydrationInCooldown && !hasUsedAdBonusThisCooldown else { return }
        hasUsedAdBonusThisCooldown = true
        extraAdRecordAllowance = 1
        UserDefaults.standard.set(true, forKey: Self.hasUsedAdBonusKey)
        UserDefaults.standard.set(1, forKey: Self.extraAdAllowanceKey)
        objectWillChange.send()
    }
    
    /// Atomically triggers a Quick Add preset with reentrancy lock and a 15-minute persistent cooldown.
    @discardableResult
    @MainActor
    public func triggerQuickAdd(
        amountML: Double,
        drinkType: DrinkType? = nil,
        customDrink: CustomDrink? = nil,
        note: String? = nil,
        timestamp: Date = Date()
    ) -> Bool {
        // 1. Reentrancy guard to prevent spam double-clicking
        guard !isQuickAddProcessing else {
            return false
        }
        isQuickAddProcessing = true
        defer { isQuickAddProcessing = false }
        
        // 2. Hydration quota check against persistent timestamp & allowance
        updateQuickAddCooldownState(at: timestamp)
        guard canAddNewRecord else {
            AppHaptics.warning()
            return false
        }
        
        // 3. Perform addition
        return addWater(
            amountML: amountML,
            drinkType: drinkType,
            customDrink: customDrink,
            note: note,
            timestamp: timestamp
        )
    }
    
    public func resetQuickAddCooldownForTesting() {
        quickAddCooldownExpiryTimestamp = 0
        hasUsedAdBonusThisCooldown = false
        extraAdRecordAllowance = 0
        UserDefaults.standard.removeObject(forKey: Self.quickAddCooldownExpiryKey)
        UserDefaults.standard.removeObject(forKey: Self.hasUsedAdBonusKey)
        UserDefaults.standard.removeObject(forKey: Self.extraAdAllowanceKey)
        updateQuickAddCooldownState()
    }
    
    public func setQuickAddCooldownExpiryForTesting(_ expiry: TimeInterval) {
        quickAddCooldownExpiryTimestamp = expiry
        updateQuickAddCooldownState()
    }
    
    public func setAdBonusUsedForTesting(_ used: Bool) {
        hasUsedAdBonusThisCooldown = used
        UserDefaults.standard.set(used, forKey: Self.hasUsedAdBonusKey)
    }
    
    public func setExtraAdAllowanceForTesting(_ allowance: Int) {
        extraAdRecordAllowance = allowance
        UserDefaults.standard.set(allowance, forKey: Self.extraAdAllowanceKey)
    }
    
    // MARK: - Hydration Actions
    
    private var isAddWaterProcessing: Bool = false
    
    @discardableResult
    public func addWater(
        amountML: Double,
        drinkType: DrinkType? = nil,
        customDrink: CustomDrink? = nil,
        note: String? = nil,
        timestamp: Date = Date(),
        ignoreRetroactiveLimit: Bool = false,
        ignoreCooldown: Bool = false
    ) -> Bool {
        // Reentrancy guard to prevent rapid double-clicks and race conditions
        guard !isAddWaterProcessing else { return false }
        isAddWaterProcessing = true
        defer { isAddWaterProcessing = false }
        
        guard let context = modelContext, amountML > 0 else { return false }
        
        let isRetroactive = isDateRetroactive(timestamp)
        if isRetroactive && !ignoreRetroactiveLimit && !canPerformRetroactiveLog(for: timestamp) {
            AppHaptics.warning()
            showPaywallSheet = true
            return false
        }
        
        // Cooldown & Quota check for Free users (Quick Add, Custom Add, Retroactive Add)
        let shouldCheckCooldown = !isPro && !ignoreCooldown && !ignoreRetroactiveLimit
        if shouldCheckCooldown {
            updateQuickAddCooldownState(at: timestamp)
            guard canAddNewRecord else {
                AppHaptics.warning()
                return false
            }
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
        
        if isRetroactive && !ignoreRetroactiveLimit {
            EntitlementService.shared.recordRetroactiveLogUsed(on: Date(), userProfile: userProfile)
        }
        
        do {
            try context.save()
        } catch {
            print("Failed to save WaterRecord: \(error)")
            return false
        }
        
        // Hydration Quota & Cooldown update: ONLY after WaterRecord is successfully persisted
        if shouldCheckCooldown {
            if extraAdRecordAllowance > 0 {
                // Consumed ad reward allowance: deduct 1, keep original cooldown running uninterrupted
                extraAdRecordAllowance = max(0, extraAdRecordAllowance - 1)
                UserDefaults.standard.set(extraAdRecordAllowance, forKey: Self.extraAdAllowanceKey)
                updateQuickAddCooldownState(at: timestamp)
            } else {
                // Normal free record: start 15-minute persistent cooldown
                let newExpiry = timestamp.timeIntervalSince1970 + Self.quickAddCooldownDuration
                quickAddCooldownExpiryTimestamp = newExpiry
                hasUsedAdBonusThisCooldown = false
                extraAdRecordAllowance = 0
                UserDefaults.standard.set(false, forKey: Self.hasUsedAdBonusKey)
                UserDefaults.standard.set(0, forKey: Self.extraAdAllowanceKey)
                updateQuickAddCooldownState(at: timestamp)
            }
        }
        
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { [weak self] in
            withAnimation {
                self?.showAddSuccessAnimation = false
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
        
        // Evaluate goal day progress and trigger dog unlock if goal reached
        evaluateGoalDayProgress(for: timestamp)
        
        return true
    }
    
    @discardableResult
    public func addRecord(
        amountML: Double? = nil,
        volume: Double? = nil,
        drinkType: DrinkType? = nil,
        customDrink: CustomDrink? = nil,
        note: String? = nil,
        timestamp: Date = Date(),
        ignoreCooldown: Bool = false
    ) -> WaterRecord? {
        let amount = volume ?? amountML ?? 0.0
        guard amount > 0 else { return nil }
        guard addWater(
            amountML: amount,
            drinkType: drinkType,
            customDrink: customDrink,
            note: note,
            timestamp: timestamp,
            ignoreCooldown: ignoreCooldown
        ) else { return nil }
        
        return todayRecords.first { $0.timestamp == timestamp && $0.amountML == amount } ?? allRecords.first
    }
    
    @discardableResult
    public func addRecord(
        customDrink: CustomDrink,
        volume: Double = 400,
        note: String? = nil,
        timestamp: Date = Date(),
        ignoreCooldown: Bool = false
    ) -> WaterRecord? {
        addRecord(volume: volume, customDrink: customDrink, note: note, timestamp: timestamp, ignoreCooldown: ignoreCooldown)
    }
    
    @discardableResult
    public func addRecord(
        drinkType: DrinkType,
        volume: Double = 250,
        note: String? = nil,
        timestamp: Date = Date(),
        ignoreCooldown: Bool = false
    ) -> WaterRecord? {
        addRecord(volume: volume, drinkType: drinkType, note: note, timestamp: timestamp, ignoreCooldown: ignoreCooldown)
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
        evaluateGoalDayProgress(for: newTimestamp)
    }
    
    public func updateDailyGoal(_ newGoal: Double) {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.dailyGoalML = max(1000.0, min(5000.0, newGoal))
        try? context.save()
        fetchAllData(context: context)
    }
    
    public func selectDog(_ dogID: String) {
        guard let context = modelContext, let profile = userProfile else { return }
        let targetDog = DogCatalog.dog(for: dogID)
        guard isDogActive(targetDog) else { return }
        profile.dogID = dogID
        try? context.save()
        self.userProfile = profile
        syncWithWatch()
        syncWithWidget()
        objectWillChange.send()
    }
    
    public func selectField(_ fieldID: String) {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.fieldID = fieldID
        try? context.save()
        self.userProfile = profile
        syncWithWatch()
        syncWithWidget()
        objectWillChange.send()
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
    
    // MARK: - Achievements Trigger & Reward
    
    public func checkAchievements(calendar: Calendar = .current) {
        guard let context = modelContext, let profile = userProfile else { return }
        profile.ensureDefaultDogMigration()
        
        let totalGoalDays = profile.totalGoalDays
        let currentStreak = profile.currentStreak
        let longestStreak = profile.longestStreak
        let effectiveStreak = max(currentStreak, longestStreak)
        let totalDrinksCount = allRecords.count
        let totalLiters = allRecords.reduce(0.0) { $0 + $1.hydrationAmountML } / 1000.0
        
        var completedSet = Set(profile.completedAchievementIDs)
        for userAch in unlockedAchievements {
            completedSet.insert(userAch.achievementID)
        }
        
        var newUnlockedInPass = true
        while newUnlockedInPass {
            newUnlockedInPass = false
            for ach in AchievementCatalog.allAchievements {
                guard !completedSet.contains(ach.id) else { continue }
                var shouldUnlock = false
                
                switch ach.metricType {
                case .firstGoal:
                    shouldUnlock = totalGoalDays >= 1 || progress >= 1.0 || !profile.countedGoalDates.isEmpty
                case .goalDays:
                    shouldUnlock = totalGoalDays >= Int(ach.requiredValue) || profile.countedGoalDates.count >= Int(ach.requiredValue)
                case .streakDays:
                    shouldUnlock = effectiveStreak >= Int(ach.requiredValue)
                case .drinksCount:
                    shouldUnlock = totalDrinksCount >= Int(ach.requiredValue)
                case .dogsCollected:
                    shouldUnlock = profile.everUnlockedDogIDs.count >= Int(ach.requiredValue)
                case .firstDrink:
                    shouldUnlock = !allRecords.isEmpty
                case .firstGoalReached:
                    shouldUnlock = progress >= 1.0 || totalGoalDays >= 1
                case .totalVolumeLiters:
                    shouldUnlock = totalLiters >= ach.requiredValue
                case .customDrinksCreated:
                    shouldUnlock = !customDrinks.isEmpty
                case .challengesCompleted, .fieldsUnlocked:
                    break
                }
                
                if shouldUnlock {
                    newUnlockedInPass = true
                    profile.completedAchievementIDs.append(ach.id)
                    completedSet.insert(ach.id)
                    
                    let userAch = UserAchievement(achievementID: ach.id, unlockedAt: Date())
                    context.insert(userAch)
                    self.unlockedAchievements.append(userAch)
                    
                    if ach.rewardDog {
                        let rewardDog: Dog? = nextAvailableRewardDog()
                        
                        if let rewardDog = rewardDog {
                            if !profile.unlockedDogIDs.contains(rewardDog.id) {
                                profile.unlockedDogIDs.append(rewardDog.id)
                            }
                            if !profile.everUnlockedDogIDs.contains(rewardDog.id) {
                                profile.everUnlockedDogIDs.append(rewardDog.id)
                            }
                            profile.setUnlockDate(Date(), for: rewardDog.id)
                            profile.rewardedAchievementDogIDs.append(rewardDog.id)
                            
                            let reward = AchievementReward(achievement: ach, rewardDog: rewardDog)
                            if self.currentAchievementReward == nil {
                                self.currentAchievementReward = reward
                                self.showAchievementRewardModal = true
                            } else {
                                self.pendingAchievementRewardsQueue.append(reward)
                            }
                        } else {
                            // All free dogs already collected
                            let reward = AchievementReward(achievement: ach, rewardDog: nil)
                            if self.currentAchievementReward == nil {
                                self.currentAchievementReward = reward
                                self.showAchievementRewardModal = true
                            } else {
                                self.pendingAchievementRewardsQueue.append(reward)
                            }
                        }
                    }
                }
            }
        }
        
        try? context.save()
        syncDogUnlockState()
        objectWillChange.send()
    }
    
    public func dismissAchievementReward() {
        showAchievementRewardModal = false
        currentAchievementReward = nil
        if !pendingAchievementRewardsQueue.isEmpty {
            let next = pendingAchievementRewardsQueue.removeFirst()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.currentAchievementReward = next
                self?.showAchievementRewardModal = true
            }
        }
    }
    
    public func isAchievementCompleted(_ id: String) -> Bool {
        if let profile = userProfile, profile.completedAchievementIDs.contains(id) {
            return true
        }
        return unlockedAchievements.contains { $0.achievementID == id }
    }
    
    public func progress(for achievement: Achievement) -> (current: Int, target: Int, isCompleted: Bool) {
        let target = Int(achievement.requiredValue)
        let isCompleted = isAchievementCompleted(achievement.id)
        if isCompleted {
            return (target, target, true)
        }
        
        let current: Int
        switch achievement.metricType {
        case .firstGoal:
            current = (userProfile?.totalGoalDays ?? 0) > 0 || progress >= 1.0 || !(userProfile?.countedGoalDates.isEmpty ?? true) ? 1 : 0
        case .goalDays:
            current = min(userProfile?.totalGoalDays ?? 0, target)
        case .streakDays:
            let eff = max(userProfile?.currentStreak ?? 0, userProfile?.longestStreak ?? 0)
            current = min(eff, target)
        case .drinksCount:
            current = min(allRecords.count, target)
        case .dogsCollected:
            current = min(userProfile?.everUnlockedDogIDs.count ?? 0, target)
        case .firstDrink:
            current = allRecords.isEmpty ? 0 : 1
        default:
            current = 0
        }
        return (min(current, target), target, false)
    }
    
    public var nextAchievementHint: String? {
        guard let profile = userProfile else { return nil }
        for ach in AchievementCatalog.pastoralAchievements {
            if !isAchievementCompleted(ach.id) {
                let prog = progress(for: ach)
                let remaining = max(1, prog.target - prog.current)
                switch ach.id {
                case "first_goal":
                    return LocaleHelper.isEnglish ? "Complete today's goal to unlock 'Hydration Novice'!" : "完成今日飲水目標即可解鎖『飲水新手』！"
                case "goal_7":
                    return LocaleHelper.isEnglish ? "Reach goal \(remaining) more day(s) for '7-Day Hydration'" : "再達標 \(remaining) 天完成『飲水 7 日』"
                case "streak_3":
                    return LocaleHelper.isEnglish ? "\(remaining) more day(s) streak for '3-Day Streak'" : "再連續達標 \(remaining) 天完成『連續 3 天』"
                case "streak_7":
                    return LocaleHelper.isEnglish ? "\(remaining) more day(s) streak for '7-Day Streak'" : "再連續達標 \(remaining) 天完成『連續 7 天』"
                case "goal_30":
                    return LocaleHelper.isEnglish ? "Reach goal \(remaining) more day(s) for '30-Day Hydration'" : "再達標 \(remaining) 天完成『飲水 30 日』"
                case "drinks_100":
                    return LocaleHelper.isEnglish ? "Log \(remaining) more drink(s) for '100 Drinks'" : "再喝水 \(remaining) 次完成『喝水 100 次』"
                case "collect_5":
                    return LocaleHelper.isEnglish ? "Adopt \(remaining) more dog(s) for 'Field Companions'" : "再收留 \(remaining) 隻夥伴完成『田園夥伴』"
                case "collect_10":
                    return LocaleHelper.isEnglish ? "Adopt \(remaining) more dog(s) for 'Field Dog Collector'" : "再收留 \(remaining) 隻夥伴完成『田園犬收藏家』"
                default:
                    return nil
                }
            }
        }
        return nil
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
    
    // MARK: - Goal Day & Dog Unlock Management
    
    public static func localDateKey(for date: Date, calendar: Calendar = .current) -> String {
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        let day = calendar.component(.day, from: date)
        return String(format: "%04d-%02d-%02d", year, month, day)
    }
    
    @discardableResult
    public func evaluateGoalDayProgress(for date: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let profile = userProfile else { return false }
        guard dailyGoalML > 0 else { return false }
        
        let effective = effectiveHydration(for: date)
        guard effective >= dailyGoalML else {
            return false
        }
        
        // Update lastGoalDate and reset penalty window
        if date >= (profile.lastGoalDate ?? .distantPast) {
            profile.lastGoalDate = date
            profile.lastDogPenaltyDate = nil
        }
        
        let dateKey = Self.localDateKey(for: date, calendar: calendar)
        if profile.countedGoalDates.contains(dateKey) {
            // Already counted as a goal day for this date.
            // Do not double-count even if modified or multiple additions.
            try? modelContext?.save()
            return false
        }
        
        // Distinct new goal day
        profile.countedGoalDates.append(dateKey)
        profile.totalGoalDays += 1
        
        // 1. Away Dog Restoration (FIFO) - 重新達標優先讓一隻 away dog 回歸
        var returnedDog: Dog? = nil
        if !profile.awayDogIDs.isEmpty {
            returnedDog = restoreAwayDogOnGoalAchieved()
        }
        
        // 2. Dog Unlock Progress (每累積 3 個達標日送 1 隻新田園犬)
        profile.dogUnlockProgress += 1
        var didTriggerEncounter = false
        if profile.dogUnlockProgress >= 3 {
            // Trigger 3-day unlock!
            if let pendingID = profile.pendingEncounterDogID {
                // Already has a pending encounter not yet adopted, maintain it
                let existing = DogCatalog.dog(for: pendingID)
                self.pendingEncounterDog = existing
                didTriggerEncounter = true
            } else if let nextDog = nextAvailableRewardDog() {
                profile.pendingEncounterDogID = nextDog.id
                self.pendingEncounterDog = nextDog
                didTriggerEncounter = true
            }
            profile.dogUnlockProgress = 0
        }
        
        // Sequential Event Queue: 先顯示狗回歸通知，關閉後再跳出新狗偶遇
        if let returnedDog = returnedDog {
            self.recentlyReturnedDog = returnedDog
            self.showDogReturnedAlert = true
            // If encounter was also triggered, showEncounterModal will be presented sequentially
            // after dismissDogReturnedAlert() is called
        } else if didTriggerEncounter {
            self.showEncounterModal = true
        }
        
        try? modelContext?.save()
        syncDogUnlockState()
        objectWillChange.send()
        return true
    }
    
    @discardableResult
    public func restoreAwayDogOnGoalAchieved() -> Dog? {
        guard let profile = userProfile, !profile.awayDogIDs.isEmpty else { return nil }
        // FIFO: restore the first dog that went away
        let restoredID = profile.awayDogIDs.removeFirst()
        try? modelContext?.save()
        syncDogUnlockState()
        let returnedDog = DogCatalog.dog(for: restoredID)
        return returnedDog
    }
    
    public func dismissDogReturnedAlert() {
        self.showDogReturnedAlert = false
        self.recentlyReturnedDog = nil
        // If there is a pending encounter dog, show encounter modal sequentially
        if pendingEncounterDog != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self = self, self.pendingEncounterDog != nil else { return }
                self.showEncounterModal = true
                self.objectWillChange.send()
            }
        }
    }
    
    public func nextAvailableRewardDog() -> Dog? {
        guard let profile = userProfile else { return nil }
        let currentUnlocked = Set(profile.unlockedDogIDs)
        let candidate = DogCatalog.rewardDogs.first { dog in
            !dog.premiumRequired &&
            !dog.isSpecialCollection &&
            !currentUnlocked.contains(dog.id) &&
            dog.id != profile.pendingEncounterDogID
        }
        return candidate
    }
    
    public func pickNextDogToUnlock() -> Dog? {
        return nextAvailableRewardDog()
    }
    
    public func adoptDog(_ dogID: String) {
        guard let profile = userProfile else { return }
        if !profile.unlockedDogIDs.contains(dogID) {
            profile.unlockedDogIDs.append(dogID)
        }
        if !profile.everUnlockedDogIDs.contains(dogID) {
            profile.everUnlockedDogIDs.append(dogID)
        }
        if profile.unlockDates[dogID] == nil {
            profile.setUnlockDate(Date(), for: dogID)
        }
        profile.pendingEncounterDogID = nil
        self.pendingEncounterDog = nil
        self.showEncounterModal = false
        try? modelContext?.save()
        syncDogUnlockState()
        AppHaptics.goalReached()
        objectWillChange.send()
    }
    
    public func unlockDogDirectly(_ dogID: String) {
        adoptDog(dogID)
    }
    
    public func syncDogUnlockState() {
        let isProUser = isPro
        guard let profile = userProfile, modelContext != nil else {
            objectWillChange.send()
            return
        }
        profile.ensureDefaultDogMigration()
        let validIDs = Set(DogCatalog.allDogs.map(\.id))
        if !validIDs.contains(profile.dogID) {
            profile.dogID = DogCatalog.littleWhiteDog.id
            try? modelContext?.save()
        }
        self.unlockedDogIDs = profile.unlockedDogIDs.filter { validIDs.contains($0) }
        if isProUser {
            self.awayDogIDs = []
        } else {
            self.awayDogIDs = profile.awayDogIDs.filter { validIDs.contains($0) }
        }
        self.everUnlockedDogIDs = profile.everUnlockedDogIDs.filter { validIDs.contains($0) }
        self.totalGoalDays = profile.totalGoalDays
        self.dogUnlockProgress = profile.dogUnlockProgress
        self.completedAchievementIDs = profile.completedAchievementIDs
        self.rewardedAchievementDogIDs = profile.rewardedAchievementDogIDs.filter { validIDs.contains($0) }
        
        // Ensure equipped dog is unlocked and active
        let activeDogIDs = self.unlockedDogIDs.filter { !self.awayDogIDs.contains($0) }
        let equippedDog = DogCatalog.dog(for: profile.dogID)
        if !isDogUnlocked(equippedDog) || (self.awayDogIDs.contains(profile.dogID) && !equippedDog.isSpecialCollection) {
            profile.dogID = activeDogIDs.first ?? DogCatalog.littleWhiteDog.id
            try? modelContext?.save()
        }
        
        if let pendingID = profile.pendingEncounterDogID {
            let dog = DogCatalog.dog(for: pendingID)
            self.pendingEncounterDog = dog
            if !self.showDogReturnedAlert && self.recentlyReturnedDog == nil {
                self.showEncounterModal = true
            }
        } else {
            self.pendingEncounterDog = nil
            self.showEncounterModal = false
        }
        objectWillChange.send()
    }
    
    // MARK: - Dog Care & Departure Mechanism
    
    @discardableResult
    public func checkDogCareStatus(currentDate: Date = Date(), calendar: Calendar = .current) -> Dog? {
        guard !isPro else { return nil }
        guard let context = modelContext, let profile = userProfile else { return nil }
        
        // If lastGoalDate is not yet recorded, attempt to infer from countedGoalDates
        if profile.lastGoalDate == nil {
            if profile.countedGoalDates.isEmpty {
                // New user without any goal reached: never trigger departure penalty
                return nil
            }
            if let lastCounted = profile.countedGoalDates.sorted().last {
                let parts = lastCounted.split(separator: "-").compactMap { Int($0) }
                if parts.count == 3 {
                    var comps = DateComponents()
                    comps.year = parts[0]
                    comps.month = parts[1]
                    comps.day = parts[2]
                    profile.lastGoalDate = calendar.date(from: comps)
                }
            }
        }
        
        guard let lastGoal = profile.lastGoalDate else {
            return nil
        }
        
        let startOfLastGoal = calendar.startOfDay(for: lastGoal)
        let startOfCurrent = calendar.startOfDay(for: currentDate)
        let daysSinceLastGoal = calendar.dateComponents([.day], from: startOfLastGoal, to: startOfCurrent).day ?? 0
        
        // Rule: Must be at least 10 days since last goal
        guard daysSinceLastGoal >= 10 else {
            return nil
        }
        
        // Rule: Avoid duplicate departure for same 10-day penalty window
        if let lastPenalty = profile.lastDogPenaltyDate {
            let startOfLastPenalty = calendar.startOfDay(for: lastPenalty)
            let daysSinceLastPenalty = calendar.dateComponents([.day], from: startOfLastPenalty, to: startOfCurrent).day ?? 0
            if daysSinceLastPenalty < 10 {
                return nil
            }
        }
        
        // Rule: Minimum 1 dog retained (never 0 dogs)
        let activeDogIDs = profile.unlockedDogIDs.filter { !profile.awayDogIDs.contains($0) }
        guard activeDogIDs.count > 1 else {
            return nil
        }
        
        // Select an active dog to temporarily return to the field
        // Must exclude protected dogs: littleWhiteDog, defaultYellowDog, dog_corgi_miniature / special collection
        let eligibleCandidates = activeDogIDs.filter { !DogCatalog.isDogProtectedFromPenalty(dogID: $0) }
        guard let targetDogID = eligibleCandidates.last else {
            return nil
        }
        
        // Switch companion if currently equipped dog is the one departing
        if profile.dogID == targetDogID {
            let remainingActive = activeDogIDs.filter { $0 != targetDogID }
            profile.dogID = remainingActive.first ?? DogCatalog.littleWhiteDog.id
        }
        
        profile.awayDogIDs.append(targetDogID)
        profile.lastDogPenaltyDate = currentDate
        try? context.save()
        
        syncDogUnlockState()
        
        let targetDog = DogCatalog.dog(for: targetDogID)
        self.recentlyDepartedDog = targetDog
        self.showDogDepartedAlert = true
        objectWillChange.send()
        return targetDog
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
            profile.dogID = DogCatalog.littleWhiteDog.id
            profile.fieldID = FieldCatalog.defaultField.id
            profile.currentStreak = 0
            profile.longestStreak = 0
            profile.weightKg = 60.0
            profile.notificationsEnabled = true
            profile.unlockedDogIDs = [DogCatalog.littleWhiteDog.id]
            profile.everUnlockedDogIDs = [DogCatalog.littleWhiteDog.id]
            profile.totalGoalDays = 0
            profile.dogUnlockProgress = 0
            profile.countedGoalDates = []
            profile.dogUnlockDatesJSON = "{}"
            profile.pendingEncounterDogID = nil
        }
        
        try? context.save()
        syncDogUnlockState()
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
    
    // MARK: - Widget Sync
    
    public func syncWithWidget() {
        let dog = currentDog
        WidgetDataSyncManager.shared.syncTodayHydration(
            todayIntakeML: todayEffectiveHydrationML,
            dailyGoalML: dailyGoalML,
            dogID: dog.id,
            dogName: dog.displayName
        )
    }
}
