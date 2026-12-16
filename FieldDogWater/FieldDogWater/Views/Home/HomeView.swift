//
//  HomeView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct HomeView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    @ObservedObject var notificationManager = NotificationManager.shared
    @ObservedObject var adManager = RewardedAdManager.shared
    @ObservedObject var interactionManager = DogInteractionManager.shared
    @ObservedObject var dogVoiceManager = DogVoiceManager.shared
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var showCustomAddSheet = false
    @State private var showSettingsSheet = false
    @State private var showFieldSheet = false
    @State private var selectedDrinkType: DrinkType = DrinkCatalog.defaultWater
    @State private var isDogTapped = false
    @State private var customDogTapDialogue: String? = nil
    @State private var dogPuppetState: DogPuppetState = .normal
    @State private var idleTask: Task<Void, Never>? = nil
    @State private var lastInteractionDate: Date = Date()
    
    public var body: some View {
        #if DEBUG
        let _ = {
            print("[PRO UI DEBUG] HomeView isPremiumUnlocked = \(storeManager.isPremiumUnlocked), instance = \(Unmanaged.passUnretained(storeManager).toOpaque())")
        }()
        #endif
        return NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Header (Date, App Name, Streak, Settings Button)
                    headerSection
                    
                    // MARK: - Next Reminder Pill & Field Stage Indicator
                    reminderAndStageBar
                    
                    // MARK: - Scenic Field & Interactive Dog Hero
                    scenicFieldAndDogHero
                    
                    // MARK: - Next Dog Unlock Progress Card (Core Retention - Free Users only)
                    if !storeManager.hasPremiumAccess && !viewModel.hasPremiumAccess && viewModel.unlockedRuralDogsCount < DogCatalog.ruralDogs.count {
                        nextDogUnlockProgressCard
                    }
                    
                    // MARK: - Hydration Progress Circle
                    WaterProgressCircleView(
                        progress: viewModel.progress,
                        currentML: viewModel.todayEffectiveHydrationML,
                        goalML: viewModel.dailyGoalML,
                        unit: viewModel.volumeUnit
                    )
                    .padding(.vertical, 4)
                    
                    // MARK: - Low-cost Social Sharing V1: Share Today's Goal
                    if viewModel.progress >= 1.0 {
                        Button {
                            AppHaptics.tap()
                            let payload = ShareManager.createGoalSharePayload(
                                intakeML: viewModel.todayEffectiveHydrationML,
                                goalML: viewModel.dailyGoalML,
                                dog: viewModel.currentDog,
                                volumeUnit: viewModel.volumeUnit
                            )
                            ShareManager.presentShareSheet(items: payload.activityItems)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(AppTheme.riceGold)
                                Image(systemName: "square.and.arrow.up")
                                    .font(.body.weight(.semibold))
                                Text(LocaleHelper.isEnglish ? "Share Today's Goal 💧" : "分享今日成果 💧")
                                    .font(.headline.weight(.bold))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppTheme.paddyGradient)
                                    .shadow(color: AppTheme.paddyGreen.opacity(0.35), radius: 8, y: 4)
                            )
                        }
                        .accessibilityIdentifier("home_share_goal_button")
                        .padding(.horizontal, 2)
                        .transition(.scale.combined(with: .opacity))
                    }
                    
                    // MARK: - Quick Drink Selector Bar
                    drinkSelectorBar
                    
                    // MARK: - Quick Add Buttons (+250, +350, +500, Custom)
                    quickAddActionGrid
                    
                    // MARK: - Today's Summary & Activity
                    todayStatusCard
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 70)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .sheet(isPresented: $showCustomAddSheet) {
                QuickAddSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $showSettingsSheet) {
                SettingsView(viewModel: viewModel)
            }
            .sheet(isPresented: $showFieldSheet) {
                NavigationStack {
                    FieldView(viewModel: viewModel)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(LocalizedStringKey("btn_close")) {
                                    showFieldSheet = false
                                }
                            }
                        }
                }
            }
            .sheet(isPresented: $viewModel.showEncounterModal) {
                if let dog = viewModel.pendingEncounterDog {
                    FieldEncounterView(dog: dog, viewModel: viewModel)
                }
            }
            .sheet(isPresented: $viewModel.showPaywallSheet) {
                PremiumPaywallView()
            }
            .sheet(isPresented: $viewModel.showAchievementRewardModal) {
                if let reward = viewModel.currentAchievementReward {
                    AchievementRewardView(reward: reward, viewModel: viewModel)
                }
            }
            .alert(
                LocaleHelper.isEnglish ? "A Companion Returned to the Field 🌾" : "有位田園夥伴回到田野了 🌾",
                isPresented: $viewModel.showDogDepartedAlert,
                presenting: viewModel.recentlyDepartedDog
            ) { dog in
                Button(LocaleHelper.isEnglish ? "I'll Take Good Care" : "我會好好照顧自己", role: .cancel) {
                    viewModel.showDogDepartedAlert = false
                    viewModel.recentlyDepartedDog = nil
                }
            } message: { dog in
                Text(LocaleHelper.isEnglish 
                    ? "\(dog.displayName) took a walk back to the peaceful fields. Remember to hydrate well and take care of yourself—they'll be waiting for you! 🐾"
                    : "\(dog.displayName) 先回田野散散步了。\n記得照顧好自己、多喝水，牠還會等你！🐾")
            }
            .alert(
                LocaleHelper.isEnglish ? "\(viewModel.recentlyReturnedDog?.displayName ?? "A Companion") Returned! 🌾" : "\(viewModel.recentlyReturnedDog?.displayName ?? "田園夥伴") 從田野回來了！",
                isPresented: $viewModel.showDogReturnedAlert,
                presenting: viewModel.recentlyReturnedDog
            ) { dog in
                Button(LocaleHelper.isEnglish ? "Welcome Back!" : "太棒了，歡迎回來！", role: .cancel) {
                    viewModel.dismissDogReturnedAlert()
                }
            } message: { dog in
                Text(LocaleHelper.isEnglish 
                    ? "\(dog.displayName) saw your consistent hydration and happily ran back from the field to your side! 🐾"
                    : "看到你重新達成每日飲水目標，\(dog.displayName) 開心地從田野跑回你的身邊了！🐾")
            }
            .onAppear {
                viewModel.updateQuickAddCooldownState()
                viewModel.checkDogCareStatus()
                viewModel.checkAchievements()
                viewModel.syncDogUnlockState()
                resetIdleTimer()
                
                // Appropriate timing hydration reminder prompt if user hasn't drank water yet
                if viewModel.todayTotalIntakeML == 0 && Calendar.current.component(.hour, from: Date()) >= 10 {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.spring()) {
                            dogPuppetState = .reminderPrompt
                        }
                        PuppyVoiceManager.shared.speak(.reminderToDrink)
                    }
                }
            }
            .task(id: viewModel.isQuickAddInCooldown) {
                while !Task.isCancelled && viewModel.isQuickAddInCooldown {
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                    if Task.isCancelled { break }
                    viewModel.updateQuickAddCooldownState()
                }
            }
            .onChange(of: viewModel.showAddSuccessAnimation) { _, isShowing in
                if isShowing {
                    interactionManager.triggerDrinkingSuccess()
                    
                    // Big Yellow companion voice playback
                    dogVoiceManager.playRandom(for: .drinking)
                }
            }
            .onChange(of: viewModel.showCelebrationModal) { _, isShowing in
                if isShowing {
                    interactionManager.triggerGoalCelebration()
                    dogVoiceManager.playRandom(for: .celebration, force: true)
                }
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .background {
                    interactionManager.pauseForBackground()
                    dogVoiceManager.pauseForBackground()
                    PuppyVoiceManager.shared.stopSpeaking()
                } else if newPhase == .active {
                    viewModel.updateQuickAddCooldownState()
                    interactionManager.resumeForForeground()
                    dogVoiceManager.resumeForForeground()
                }
            }
            .onDisappear {
                // Safeguard lifecycle: cancel background idle tasks and stop audio
                interactionManager.pauseForBackground()
                dogVoiceManager.pauseForBackground()
                PuppyVoiceManager.shared.stopSpeaking()
            }
            .onChange(of: storeManager.isPremiumUnlocked) { _, _ in
                viewModel.syncDogUnlockState()
            }
            .onReceive(NotificationCenter.default.publisher(for: .premiumEntitlementDidChange)) { _ in
                viewModel.syncDogUnlockState()
            }
            .overlay(
                // Celebration Overlay when 100% reached
                celebrationOverlay
            )
            .overlay(
                // Water Poured Toast Animation & Dog feedback
                waterAddedToast
            )
            .alert(
                adManager.adNotReadyTitle,
                isPresented: $adManager.showAdNotReadyAlert
            ) {
                switch adManager.adAlertAction {
                case .retryLoading:
                    Button(LocaleHelper.isEnglish ? "Retry Loading" : "重試載入") {
                        adManager.loadRewardedAd()
                    }
                    Button(LocaleHelper.isEnglish ? "Cancel" : "取消", role: .cancel) {}
                case .checkConsent:
                    Button(LocaleHelper.isEnglish ? "Check Privacy Consent" : "檢查隱私權同意") {
                        adManager.gatherPrivacyConsent { canRequest in
                            if canRequest {
                                adManager.initializeMobileAdsSDK()
                            }
                        }
                    }
                    Button(LocaleHelper.isEnglish ? "Cancel" : "取消", role: .cancel) {}
                case .dismissOnly:
                    Button(LocaleHelper.isEnglish ? "OK" : "好", role: .cancel) {}
                }
            } message: {
                Text(adManager.adNotReadyMessage)
            }
        }
        .accessibilityIdentifier("Today")
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(todayDateFormatted)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 6) {
                    Text(LocalizedStringKey("app_name"))
                        .font(.title2.weight(.black))
                        .foregroundStyle(.primary)
                    
                    if storeManager.isPremiumUnlocked {
                        PremiumBadge()
                    }
                }
            }
            
            Spacer()
            
            // Streak Pill
            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .font(.subheadline)
                    .foregroundStyle(viewModel.currentStreak > 0 ? Color.orange : Color.gray)
                
                Text(String.localizedStringWithFormat(String(localized: "unit_streak_days_format"), viewModel.currentStreak))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                Capsule()
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
            )
            
            // Settings / Profile Button
            Button {
                AppHaptics.tap()
                showSettingsSheet = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .padding(8)
                    .background(Circle().fill(AppTheme.cardSurface))
            }
            .accessibilityLabel(LocalizedStringKey("accessibility_settings_button"))
            .accessibilityIdentifier("settings_button")
        }
        .padding(.top, 8)
    }
    
    // MARK: - Reminder & Stage Info Bar
    
    private var reminderAndStageBar: some View {
        HStack(spacing: 10) {
            // Next Reminder Pill
            Button {
                AppHaptics.tap()
                showSettingsSheet = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "alarm.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AppTheme.riceGold)
                    
                    Text("\(String(localized: "home_next_reminder_label", defaultValue: "Next Reminder")): \(notificationManager.nextReminderFormatted)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(AppTheme.cardSurface)
                        .shadow(color: Color.black.opacity(0.03), radius: 3, y: 1)
                )
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            // Stage Indicator Pill
            Button {
                AppHaptics.tap()
                showFieldSheet = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "leaf.fill")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                    
                    Text(viewModel.currentFieldStage.stageName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.paddyGreen)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(AppTheme.freshSprout.opacity(0.15))
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(viewModel.currentFieldStage.stageName))
            .accessibilityIdentifier("stage_indicator_pill")
        }
    }
    
    // MARK: - Scenic Field & Interactive Dog Hero
    
    private var scenicFieldAndDogHero: some View {
        VStack(spacing: 12) {
            // Field Scene View Backdrop with Dog placed in front
            ZStack(alignment: .bottom) {
                // Field Artwork
                FieldVectorSceneView(
                    scene: viewModel.currentField,
                    stage: viewModel.currentFieldStage,
                    progress: viewModel.progress,
                    height: 200
                )
                
                // Interactive Dog Artwork & Speech Bubble
                VStack(spacing: 6) {
                    // Dog Speech Balloon
                    dogDialogueBubble
                    
                    // Dog Interactive Figure with Partitioned Zones (Ears, Head, Body, Belly) & Continuous Petting
                    ZStack {
                        DogVisualView(
                            dog: viewModel.currentDog,
                            mood: viewModel.currentDogMood,
                            size: 140,
                            puppetState: interactionManager.currentState.legacyPuppetState,
                            interactionState: interactionManager.currentState
                        )
                        .scaleEffect(isDogTapped ? 1.08 : 1.0)
                        
                        // Partitioned Touch Hitboxes:
                        // Top row: Left Ear (38), Head (64), Right Ear (38)
                        // Middle row: Body (140x44)
                        // Bottom row: Belly & Paws (140x48)
                        VStack(spacing: 0) {
                            HStack(spacing: 0) {
                                Color.clear
                                    .contentShape(Rectangle())
                                    .frame(width: 38, height: 48)
                                    .onTapGesture {
                                        handleEarsTapped()
                                    }
                                    .accessibilityLabel(Text(LocaleHelper.isEnglish ? "Puppy Left Ear (Touch)" : "大黃左耳（摸摸）"))
                                    .accessibilityIdentifier("dog_left_ear_touch_zone")
                                
                                Color.clear
                                    .contentShape(Rectangle())
                                    .frame(width: 64, height: 48)
                                    .onTapGesture {
                                        handleHeadTapped()
                                    }
                                    .accessibilityLabel(Text(LocaleHelper.isEnglish ? "Puppy Head (Pet)" : "大黃頭部（撫摸撒嬌）"))
                                    .accessibilityIdentifier("dog_head_touch_zone")
                                
                                Color.clear
                                    .contentShape(Rectangle())
                                    .frame(width: 38, height: 48)
                                    .onTapGesture {
                                        handleEarsTapped()
                                    }
                                    .accessibilityLabel(Text(LocaleHelper.isEnglish ? "Puppy Right Ear (Touch)" : "大黃右耳（摸摸）"))
                                    .accessibilityIdentifier("dog_right_ear_touch_zone")
                            }
                            
                            Color.clear
                                .contentShape(Rectangle())
                                .frame(width: 140, height: 44)
                                .onTapGesture {
                                    handleBodyTapped()
                                }
                                .accessibilityLabel(Text(LocaleHelper.isEnglish ? "Puppy Body (Play)" : "大黃身體（可愛互動）"))
                                .accessibilityIdentifier("dog_body_touch_zone")
                            
                            Color.clear
                                .contentShape(Rectangle())
                                .frame(width: 140, height: 48)
                                .onTapGesture {
                                    handleBellyTapped()
                                }
                                .accessibilityLabel(Text(LocaleHelper.isEnglish ? "Puppy Belly (Rub / Roll)" : "大黃肚子（摸肚翻肚）"))
                                .accessibilityIdentifier("dog_belly_touch_zone")
                        }
                        .gesture(
                            DragGesture(minimumDistance: 25)
                                .onEnded { _ in
                                    handleContinuousPetting()
                                }
                        )
                    }
                    .frame(width: 140, height: 140)
                    .accessibilityIdentifier("dog_artwork_button")
                }
                .padding(.bottom, 8)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.06), radius: 10, y: 4)
            
            // Dog Name & Stage Title
            HStack(spacing: 8) {
                Text(viewModel.currentDog.displayName)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .accessibilityIdentifier("home_current_dog_name")
                
                Text("·")
                    .foregroundStyle(.secondary)
                
                Text(viewModel.currentField.displayName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Dog Virtual Companion Interaction Handlers (Phase 1)
    
    private func resetIdleTimer() {
        interactionManager.restartIdleSleepTimer()
    }
    
    private func handleHeadTapped() {
        AppHaptics.tap()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
            isDogTapped = true
        }
        interactionManager.petHead()
        dogVoiceManager.playRandom(for: .petting)
        
        let dogName = viewModel.currentDog.displayName
        let dialogue: String
        if LocaleHelper.isEnglish {
            dialogue = [
                "\(dogName) nuzzles into your palm happily! 💕",
                "Woof woof! I love you, master! 🐾",
                "\(dogName) tilts its head and winks at you! ✨"
            ].randomElement()!
        } else {
            dialogue = [
                "\(dogName) 舒服地蹭著你的手心！💕",
                "汪汪～最喜歡主人了！🐾",
                "\(dogName) 歪著頭對你撒嬌！✨"
            ].randomElement()!
        }
        customDogTapDialogue = dialogue
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { isDogTapped = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            withAnimation {
                if customDogTapDialogue == dialogue { customDogTapDialogue = nil }
            }
        }
    }
    
    private func handleEarsTapped() {
        AppHaptics.tap()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isDogTapped = true
        }
        interactionManager.petEars()
        dogVoiceManager.play(BigYellowVoiceCatalog.petting02)
        
        let dogName = viewModel.currentDog.displayName
        let dialogue = LocaleHelper.isEnglish
            ? "\(dogName)'s soft ears twitch playfully! 🐾✨"
            : "\(dogName) 輕輕抖了抖耳朵，軟呼呼的好舒服！🐾✨"
        customDogTapDialogue = dialogue
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { isDogTapped = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            withAnimation {
                if customDogTapDialogue == dialogue { customDogTapDialogue = nil }
            }
        }
    }
    
    private func handleBodyTapped() {
        AppHaptics.tap()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
            isDogTapped = true
        }
        interactionManager.petBody()
        dogVoiceManager.playRandom(for: .petting)
        
        let dogName = viewModel.currentDog.displayName
        let dialogue: String
        if let bodyAction = interactionManager.lastPettingType, case .body(let action) = bodyAction {
            if LocaleHelper.isEnglish {
                switch action {
                case .bounce: dialogue = "\(dogName) does an excited happy bounce! 🐶"
                case .playfulWiggle: dialogue = "\(dogName) wiggles tail and hips playfully! 🐾"
                case .gentleStretch: dialogue = "\(dogName) stretches out, ready for good water! 🌾"
                }
            } else {
                switch action {
                case .bounce: dialogue = "\(dogName) 開心地原地小跳躍！🐶"
                case .playfulWiggle: dialogue = "\(dogName) 搖頭晃腦、扭動屁股！🐾"
                case .gentleStretch: dialogue = "\(dogName) 伸了個舒服的懶腰！🌾"
                }
            }
        } else {
            dialogue = LocaleHelper.isEnglish ? "\(dogName) wiggles happily! 🐾" : "\(dogName) 開心地扭了扭！🐾"
        }
        customDogTapDialogue = dialogue
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { isDogTapped = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            withAnimation {
                if customDogTapDialogue == dialogue { customDogTapDialogue = nil }
            }
        }
    }
    
    private func handleBellyTapped() {
        AppHaptics.tap()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
            isDogTapped = true
        }
        interactionManager.petBelly()
        
        if interactionManager.currentState == .petting(.bellyRoll) {
            dogVoiceManager.play(BigYellowVoiceCatalog.petting05)
        } else {
            dogVoiceManager.play(BigYellowVoiceCatalog.petting04)
        }
        
        let dogName = viewModel.currentDog.displayName
        let dialogue: String
        if interactionManager.currentState == .petting(.bellyRoll) {
            dialogue = LocaleHelper.isEnglish
                ? "\(dogName) happily rolls over and shows its belly! 💕🐾"
                : "\(dogName) 舒服地翻開肚肚，對你完全信任撒嬌！💕🐾"
        } else {
            dialogue = LocaleHelper.isEnglish
                ? "\(dogName) leans back, enjoying your gentle belly rub! ✨"
                : "\(dogName) 抬起小爪爪，開心地享受摸肚肚！✨"
        }
        customDogTapDialogue = dialogue
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { isDogTapped = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            withAnimation {
                if customDogTapDialogue == dialogue { customDogTapDialogue = nil }
            }
        }
    }
    
    private func handleContinuousPetting() {
        AppHaptics.tap()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
            isDogTapped = true
        }
        interactionManager.triggerContinuousPetting()
        dogVoiceManager.play(BigYellowVoiceCatalog.petting07)
        
        let dogName = viewModel.currentDog.displayName
        let dialogue = LocaleHelper.isEnglish
            ? "\(dogName) is completely mesmerized by your gentle petting! ✨💕"
            : "\(dogName) 被摸得陶醉瞇起眼睛，舒服極了～✨💕"
        customDogTapDialogue = dialogue
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation { isDogTapped = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
            withAnimation {
                if customDogTapDialogue == dialogue { customDogTapDialogue = nil }
            }
        }
    }
    
    // MARK: - Next Dog Unlock Progress Card (Core Retention)
    
    private var nextDogUnlockProgressCard: some View {
        let progress = viewModel.dogUnlockProgress
        let daysLeft = max(1, 3 - progress)
        let subtitleText: String = {
            if LocaleHelper.isEnglish {
                if progress == 0 {
                    return "Reach goal for 3 days to meet a new dog!"
                } else {
                    return "Reach goal for \(daysLeft) more day\(daysLeft == 1 ? "" : "s") to meet a new dog!"
                }
            } else {
                return "再達標 \(daysLeft) 天，就能遇見新的狗狗！"
            }
        }()
        
        return HStack(spacing: 12) {
            Image(systemName: "pawprint.fill")
                .font(.title3)
                .foregroundStyle(AppTheme.riceGold)
                .padding(10)
                .background(
                    Circle()
                        .fill(AppTheme.riceGold.opacity(0.15))
                )
            
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(LocaleHelper.isEnglish ? "🐕 Next Field Companion" : "🐕 下一位田園夥伴")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                    
                    Spacer()
                    
                    Text("\(progress) / 3")
                        .font(.subheadline.weight(.black))
                        .foregroundStyle(AppTheme.paddyGreen)
                }
                
                Text(subtitleText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                
                // 3 Dot/Capsule Progress Indicator: ○ ○ ●
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { index in
                        Capsule()
                            .fill(index < progress ? AppTheme.paddyGreen : Color.secondary.opacity(0.2))
                            .frame(height: 6)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(.top, 2)
                
                // Next Achievement Hint
                if let hint = viewModel.nextAchievementHint {
                    HStack(spacing: 5) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppTheme.riceGold)
                        Text(hint)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(LocaleHelper.isEnglish ? "Next Companion Unlock Progress: \(progress) of 3 days completed" : "下一位田園夥伴解鎖進度：已達標 \(progress) / 3 天")
        .accessibilityIdentifier("next_dog_unlock_progress_card")
    }
    
    // MARK: - Dog Dialogue Bubble & Subtitle Sync (Phase 2)
    
    private var dogDialogueBubble: some View {
        HStack(spacing: 6) {
            if let activeSubtitle = dogVoiceManager.currentSubtitle, !activeSubtitle.isEmpty {
                // Synchronized Voice Subtitle
                Image(systemName: "speaker.wave.2.fill")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.paddyGreen)
                
                Text(activeSubtitle)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.paddyGreen)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            } else {
                // Regular mood or tap dialogue
                Text(viewModel.currentDogMood.expressionEmoji)
                    .font(.caption)
                
                Text(customDogTapDialogue ?? (viewModel.lastFeedbackDialogue.isEmpty ? viewModel.currentDogMood.dialogue : viewModel.lastFeedbackDialogue))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.paddyGreen)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(AppTheme.cardSurface)
                .overlay(
                    Capsule().stroke(AppTheme.freshSprout.opacity(0.4), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)
        )
        .allowsHitTesting(false)
        .accessibilityIdentifier("dog_dialogue_bubble")
    }
    
    // MARK: - Quick Drink Selector Bar
    
    private var drinkSelectorBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(DrinkCatalog.freeDrinks) { drink in
                    let isSelected = selectedDrinkType.id == drink.id
                    Button {
                        AppHaptics.tap()
                        selectedDrinkType = drink
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: drink.icon)
                                .font(.caption.weight(.bold))
                            Text(drink.displayName)
                                .font(.subheadline.weight(.semibold))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(isSelected ? AppTheme.waterBlue : AppTheme.cardSurface)
                                .shadow(color: isSelected ? AppTheme.waterBlue.opacity(0.3) : Color.clear, radius: 4, y: 2)
                        )
                        .foregroundStyle(isSelected ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 2)
        }
    }
    
    // MARK: - Quick Add Buttons Grid
    
    private var quickAddActionGrid: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                let presets = viewModel.volumeUnit.quickAddPresets
                ForEach(0..<presets.count, id: \.self) { index in
                    let preset = presets[index]
                    quickAddPresetButton(display: preset.display, ml: preset.ml, label: preset.label)
                }
                
                // Custom button (Always unconstrained for real manual logs)
                Button {
                    AppHaptics.tap()
                    showCustomAddSheet = true
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "slider.horizontal.3")
                            .font(.title3.weight(.bold))
                        Text(LocalizedStringKey("home_btn_custom"))
                            .font(.caption.weight(.bold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 68)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(AppTheme.cardSurface)
                            .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                    )
                    .foregroundStyle(.primary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(LocalizedStringKey("accessibility_custom_add"))
                .accessibilityIdentifier("quick_add_custom")
            }
            
            // Cooldown indicator & Rewarded Ad Quick Add Section (Free Users Only)
            if !viewModel.hasPremiumAccess && !storeManager.hasPremiumAccess && viewModel.isHydrationInCooldown {
                rewardedAdQuickAddSection
            }
        }
    }
    
    // MARK: - Rewarded Ad Quick Add Section (UX Optimization)
    
    private var rewardedAdQuickAddSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Case 1: Can watch ad to unlock 1 extra record
            if viewModel.canWatchAdForExtraRecord {
                VStack(alignment: .leading, spacing: 8) {
                    // Header: Cooldown status & countdown
                    HStack(spacing: 6) {
                        Image(systemName: "timer")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.orange)
                        
                        Text(LocaleHelper.isEnglish
                             ? "Hydration cooling down (\(viewModel.quickAddCooldownFormatted))"
                             : "喝水額度冷卻中 (\(viewModel.quickAddCooldownFormatted))")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.primary)
                            .accessibilityIdentifier("home_cooldown_timer_label")
                        
                        Spacer()
                    }
                    
                    // Rewarded Ad Action Button
                    Button {
                        AppHaptics.tap()
                        if !adManager.canRequestAds {
                            adManager.gatherPrivacyConsent { canRequest in
                                if canRequest {
                                    adManager.initializeMobileAdsSDK()
                                }
                            }
                        } else if adManager.isAdLoaded {
                            adManager.showRewardedAd(
                                onUserEarnedReward: {
                                    withAnimation {
                                        viewModel.claimAdRewardForExtraRecord()
                                    }
                                    AppHaptics.success()
                                },
                                onError: { _ in
                                    AppHaptics.warning()
                                }
                            )
                        } else if adManager.lastLoadError != nil {
                            adManager.loadRewardedAd()
                        } else {
                            adManager.showRewardedAd(
                                onUserEarnedReward: {
                                    withAnimation {
                                        viewModel.claimAdRewardForExtraRecord()
                                    }
                                    AppHaptics.success()
                                },
                                onError: { _ in
                                    AppHaptics.warning()
                                }
                            )
                        }
                    } label: {
                        HStack(spacing: 8) {
                            if adManager.isAdLoading {
                                ProgressView()
                                    .tint(AppTheme.waterBlue)
                                    .scaleEffect(0.8)
                                Text(LocaleHelper.isEnglish ? "Loading Ad, please wait..." : "廣告載入中，請稍候⋯")
                                    .font(.subheadline.weight(.bold))
                            } else if !adManager.canRequestAds {
                                Image(systemName: "hand.raised.fill")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.orange)
                                Text(LocaleHelper.isEnglish ? "Privacy Consent Incomplete" : "隱私同意尚未完成，點擊設定")
                                    .font(.subheadline.weight(.bold))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                            } else if adManager.lastLoadError != nil && !adManager.isAdLoaded {
                                Image(systemName: "arrow.clockwise.circle.fill")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.orange)
                                Text(LocaleHelper.isEnglish ? "Ad Load Failed · Tap to Retry" : "廣告載入失敗 · 點擊重試")
                                    .font(.subheadline.weight(.bold))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                            } else {
                                Image(systemName: "play.rectangle.fill")
                                    .font(.subheadline.weight(.bold))
                                Text(LocaleHelper.isEnglish ? "Watch Ad for +1 Record" : "看廣告，額外新增一筆")
                                    .font(.subheadline.weight(.bold))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(adManager.lastLoadError != nil && !adManager.isAdLoaded
                                      ? Color.orange.opacity(0.12)
                                      : (!adManager.canRequestAds ? Color.orange.opacity(0.12) : AppTheme.waterBlue.opacity(0.12)))
                        )
                        .foregroundStyle(adManager.lastLoadError != nil && !adManager.isAdLoaded
                                         ? Color.orange
                                         : (!adManager.canRequestAds ? Color.orange : AppTheme.waterBlue))
                    }
                    .buttonStyle(.plain)
                    .disabled(adManager.isAdLoading || adManager.isShowingAd)
                    .accessibilityIdentifier("home_rewarded_ad_button")
                    .accessibilityIdentifier("unlock_ad_button")
                    
                    // Clear explanation
                    HStack(alignment: .top, spacing: 4) {
                        Image(systemName: "info.circle")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(LocaleHelper.isEnglish
                             ? "Watch a full video ad to unlock 1 record · 15m cooldown continues normally"
                             : "完整觀看廣告即可解鎖 1 次喝水紀錄 · 15 分鐘冷卻倒數不受影響")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppTheme.cardSurface)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                )
                .transition(.opacity)
            }
            // Case 2: Ad bonus is active & unlocked (1 allowance ready to be used)
            else if viewModel.extraAdRecordAllowance > 0 {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "gift.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.purple)
                        
                        Text(LocaleHelper.isEnglish ? "Bonus Record Active: +1 Available" : "額外額度已就緒：可新增 1 筆")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.purple)
                            .accessibilityIdentifier("home_ad_bonus_ready_badge")
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "timer")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.orange)
                            Text(viewModel.quickAddCooldownFormatted)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.orange)
                        }
                        .accessibilityIdentifier("home_cooldown_timer_label")
                    }
                    
                    Text(LocaleHelper.isEnglish
                         ? "Cooldown continues in background · 1 allowance deducts after saving record"
                         : "冷卻時間持續倒數中 · 成功儲存紀錄後扣除額外額度")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(Color.purple.opacity(0.08))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.purple.opacity(0.2), lineWidth: 1)
                )
                .transition(.opacity)
            }
            // Case 3: Ad bonus has already been used in this cooldown cycle
            else if viewModel.hasUsedAdBonusThisCooldown {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: "timer")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.orange)
                        
                        Text(LocaleHelper.isEnglish
                             ? "Hydration cooling down (\(viewModel.quickAddCooldownFormatted))"
                             : "喝水額度冷卻中 (\(viewModel.quickAddCooldownFormatted))")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .accessibilityIdentifier("home_cooldown_timer_label")
                        
                        Spacer()
                    }
                    
                    HStack(alignment: .top, spacing: 4) {
                        Image(systemName: "info.circle")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(LocaleHelper.isEnglish
                             ? "Ad bonus used for this cycle · Upgrade to PRO for unlimited records"
                             : "本週期額外額度已使用完畢 · 倒數結束即可再次新增，或升級 PRO 享無限次喝水")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .accessibilityIdentifier("home_ad_bonus_used_label")
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppTheme.cardSurface)
                        .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
                )
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 2)
    }
    
    private func quickAddPresetButton(display: String, ml: Double, label: String) -> some View {
        let isBlocked = !viewModel.canAddNewRecord
        return Button {
            viewModel.triggerQuickAdd(amountML: ml, drinkType: selectedDrinkType)
        } label: {
            VStack(spacing: 4) {
                if isBlocked {
                    Text(viewModel.quickAddCooldownFormatted)
                        .font(.headline.weight(.black))
                        .foregroundStyle(.secondary)
                    Text(LocaleHelper.isEnglish ? "Cooldown" : "冷卻中")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary.opacity(0.8))
                } else {
                    HStack(spacing: 2) {
                        Text(display)
                            .font(.headline.weight(.black))
                        if viewModel.extraAdRecordAllowance > 0 {
                            Image(systemName: "gift.fill")
                                .font(.caption2)
                                .foregroundStyle(.purple)
                        }
                    }
                    Text(viewModel.volumeUnit.symbol)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isBlocked ? Color.secondary.opacity(0.08) : AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(isBlocked ? Color.secondary.opacity(0.15) : (viewModel.extraAdRecordAllowance > 0 ? Color.purple.opacity(0.4) : AppTheme.waterBlue.opacity(0.15)), lineWidth: 1)
            )
            .foregroundStyle(isBlocked ? Color.secondary : (viewModel.extraAdRecordAllowance > 0 ? Color.purple : AppTheme.waterBlue))
        }
        .buttonStyle(.plain)
        .disabled(isBlocked)
        .accessibilityLabel(isBlocked ? "\(label) (\(viewModel.quickAddCooldownFormatted))" : label)
        .accessibilityIdentifier("quick_add_\(Int(ml))")
    }
    
    // MARK: - Today Status Card
    
    private var todayStatusCard: some View {
        CountrysideHeaderCard(
            title: String(localized: "home_today_activity"),
            subtitle: String.localizedStringWithFormat(String(localized: "unit_logs_count_format"), viewModel.todayRecords.count),
            icon: "leaf.fill"
        ) {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(viewModel.currentField.displayName)
                            .font(.subheadline.weight(.bold))
                        Text(viewModel.currentFieldStage.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    // Field Miniature preview
                    FieldVectorSceneView(
                        scene: viewModel.currentField,
                        stage: viewModel.currentFieldStage,
                        progress: viewModel.progress,
                        height: 60
                    )
                    .frame(width: 90)
                }
                
                if !viewModel.todayRecords.isEmpty {
                    Divider()
                    
                    // Recent 3 records
                    VStack(spacing: 8) {
                        ForEach(viewModel.todayRecords.prefix(3)) { record in
                            let drink = viewModel.drink(for: record)
                            HStack(spacing: 8) {
                                Image(systemName: record.displayDrinkIcon)
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: drink.colorHex))
                                
                                Text(record.displayDrinkName)
                                    .font(.caption.weight(.medium))
                                
                                Spacer()
                                
                                Text(record.timestamp, format: .dateTime.hour().minute())
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                
                                Text("+\(viewModel.formatVolume(ml: record.amountML))")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppTheme.waterBlue)
                            }
                        }
                    }
                } else {
                    Text(LocalizedStringKey("home_no_records_today"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 4)
                }
            }
        }
    }
    
    // MARK: - Celebration Modal Overlay
    
    @ViewBuilder
    private var celebrationOverlay: some View {
        if viewModel.showCelebrationModal {
            ZStack {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture {
                        viewModel.showCelebrationModal = false
                    }
                
                ConfettiView()
                
                VStack(spacing: 16) {
                    DogVisualView(
                        dog: viewModel.currentDog,
                        mood: .fullyHydrated,
                        size: 130,
                        puppetState: .celebrateGoal
                    )
                    
                    Text(LocalizedStringKey("home_celebration_title"))
                        .font(.title2.weight(.black))
                        .foregroundStyle(.primary)
                    
                    Text(LocalizedStringKey("home_celebration_desc"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 12)
                    
                    Button {
                        AppHaptics.tap()
                        viewModel.showCelebrationModal = false
                        let payload = ShareManager.createGoalSharePayload(
                            intakeML: viewModel.todayEffectiveHydrationML,
                            goalML: viewModel.dailyGoalML,
                            dog: viewModel.currentDog,
                            volumeUnit: viewModel.volumeUnit
                        )
                        ShareManager.presentShareSheet(items: payload.activityItems)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "sparkles")
                                .foregroundStyle(AppTheme.riceGold)
                            Image(systemName: "square.and.arrow.up")
                                .font(.body.weight(.semibold))
                            Text(LocaleHelper.isEnglish ? "Share Today's Goal 💧" : "分享今日成果 💧")
                                .font(.headline.weight(.bold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(AppTheme.paddyGradient)
                        )
                    }
                    .accessibilityIdentifier("celebration_share_button")
                    
                    Button {
                        AppHaptics.tap()
                        viewModel.showCelebrationModal = false
                    } label: {
                        Text(LocalizedStringKey("btn_done"))
                            .font(.headline.weight(.medium))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(AppTheme.cardSurface)
                        .shadow(radius: 20)
                )
                .padding(.horizontal, 32)
            }
            .transition(.opacity.combined(with: .scale))
        }
    }
    
    // MARK: - Water Added Toast & Feedback
    
    @ViewBuilder
    private var waterAddedToast: some View {
        if viewModel.showAddSuccessAnimation {
            VStack {
                Spacer()
                
                HStack(spacing: 12) {
                    DogVisualView(
                        dog: viewModel.currentDog,
                        mood: .cheerful,
                        size: 44,
                        isAnimated: false
                    )
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text(String.localizedStringWithFormat(String(localized: "home_water_added_toast_format"), Int(viewModel.lastAddedAmount)))
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(.white)
                        
                        if !viewModel.lastFeedbackDialogue.isEmpty {
                            Text(viewModel.lastFeedbackDialogue)
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.white.opacity(0.95))
                                .lineLimit(1)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(AppTheme.waterBlue)
                        .shadow(color: AppTheme.waterBlue.opacity(0.4), radius: 8, y: 4)
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
    
    private var todayDateFormatted: String {
        Date.now.formatted(.dateTime.month().day().weekday(.wide))
    }
}
