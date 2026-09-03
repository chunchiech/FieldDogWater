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
    
    @State private var showCustomAddSheet = false
    @State private var showSettingsSheet = false
    @State private var selectedDrinkType: DrinkType = DrinkCatalog.defaultWater
    @State private var isDogTapped = false
    @State private var customDogTapDialogue: String? = nil
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Header (Date, App Name, Streak, Settings Button)
                    headerSection
                    
                    // MARK: - Next Reminder Pill & Field Stage Indicator
                    reminderAndStageBar
                    
                    // MARK: - Scenic Field & Interactive Dog Hero
                    scenicFieldAndDogHero
                    
                    // MARK: - Hydration Progress Circle
                    WaterProgressCircleView(
                        progress: viewModel.progress,
                        currentML: viewModel.todayEffectiveHydrationML,
                        goalML: viewModel.dailyGoalML,
                        unit: viewModel.volumeUnit
                    )
                    .padding(.vertical, 4)
                    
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
            .sheet(isPresented: $viewModel.showPaywallSheet) {
                PremiumPaywallView()
            }
            .overlay(
                // Celebration Overlay when 100% reached
                celebrationOverlay
            )
            .overlay(
                // Water Poured Toast Animation & Dog feedback
                waterAddedToast
            )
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
                    
                    // Dog Interactive Figure
                    Button {
                        AppHaptics.tap()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                            isDogTapped = true
                        }
                        
                        let dogName = viewModel.currentDog.displayName
                        let randomDialogue: String?
                        if LocaleHelper.isEnglish {
                            randomDialogue = [
                                "\(dogName) is wagging its tail happily!",
                                viewModel.currentDogMood.dialogue,
                                "The field is growing a little more 🌱",
                                "Woof! Great hydration today! 🐾"
                            ].randomElement()
                        } else {
                            randomDialogue = [
                                String.localizedStringWithFormat(String(localized: "notif_afternoon_dynamic_title", defaultValue: "%@ is wagging its tail happily!"), dogName),
                                viewModel.currentDogMood.dialogue,
                                String(localized: "dog_feedback_field_growing", defaultValue: "The field is growing taller! 🌱"),
                                String(localized: "dog_feedback_great_job", defaultValue: "Woof! Great hydration today! 🐾")
                            ].randomElement()
                        }
                        
                        customDogTapDialogue = randomDialogue
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            withAnimation {
                                isDogTapped = false
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                            withAnimation {
                                customDogTapDialogue = nil
                            }
                        }
                    } label: {
                        DogVisualView(
                            dog: viewModel.currentDog,
                            mood: viewModel.currentDogMood,
                            size: 140
                        )
                        .scaleEffect(isDogTapped ? 1.15 : 1.0)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(LocalizedStringKey("accessibility_dog_artwork"))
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
                
                Text("·")
                    .foregroundStyle(.secondary)
                
                Text(viewModel.currentField.displayName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: - Dog Dialogue Bubble
    
    private var dogDialogueBubble: some View {
        HStack(spacing: 6) {
            Text(viewModel.currentDogMood.expressionEmoji)
                .font(.caption)
            
            Text(customDogTapDialogue ?? (viewModel.lastFeedbackDialogue.isEmpty ? viewModel.currentDogMood.dialogue : viewModel.lastFeedbackDialogue))
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.paddyGreen)
                .lineLimit(1)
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
        HStack(spacing: 12) {
            let presets = viewModel.volumeUnit.quickAddPresets
            ForEach(0..<presets.count, id: \.self) { index in
                let preset = presets[index]
                quickAddPresetButton(display: preset.display, ml: preset.ml, label: preset.label)
            }
            
            // Custom button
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
    }
    
    private func quickAddPresetButton(display: String, ml: Double, label: String) -> some View {
        Button {
            viewModel.addWater(amountML: ml, drinkType: selectedDrinkType)
        } label: {
            VStack(spacing: 4) {
                Text(display)
                    .font(.headline.weight(.black))
                Text(viewModel.volumeUnit.symbol)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.waterBlue.opacity(0.15), lineWidth: 1)
            )
            .foregroundStyle(AppTheme.waterBlue)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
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
                    if viewModel.currentDog.isChibi3DStyle {
                        Image("DogCelebrationGoal")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 140, height: 140)
                            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                            .shadow(color: AppTheme.riceGold.opacity(0.45), radius: 12, y: 6)
                    } else {
                        DogVisualView(
                            dog: viewModel.currentDog,
                            mood: .fullyHydrated,
                            size: 130
                        )
                    }
                    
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
                    } label: {
                        Text(LocalizedStringKey("btn_done"))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(AppTheme.paddyGradient)
                            )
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
                    if viewModel.currentDog.isChibi3DStyle {
                        Image("DogDrinkingWater")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.4), lineWidth: 1.5))
                            .shadow(radius: 4)
                    } else {
                        DogVisualView(
                            dog: viewModel.currentDog,
                            mood: .cheerful,
                            size: 44,
                            isAnimated: false
                        )
                    }
                    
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
