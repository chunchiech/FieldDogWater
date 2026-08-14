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
    
    @State private var showCustomAddSheet = false
    @State private var showSettingsSheet = false
    @State private var selectedDrinkType: DrinkType = DrinkCatalog.defaultWater
    @State private var isDogTapped = false
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // MARK: - Header (Date, Streak, Pro Badge)
                    headerSection
                    
                    // MARK: - Dog Mood Banner & Vector Character
                    dogInteractiveHero
                    
                    // MARK: - Hydration Progress Circle
                    WaterProgressCircleView(
                        progress: viewModel.progress,
                        currentML: viewModel.todayEffectiveHydrationML,
                        goalML: viewModel.dailyGoalML
                    )
                    .padding(.vertical, 8)
                    
                    // MARK: - Quick Drink Selector Bar
                    drinkSelectorBar
                    
                    // MARK: - Quick Add Buttons (+250, +350, +500, Custom)
                    quickAddActionGrid
                    
                    // MARK: - Today's Summary & Field Status Card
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
                // Water Poured Toast Animation
                waterAddedToast
            )
        }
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
            
            // Settings Button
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
    
    // MARK: - Dog Hero & Interactive Mood
    
    private var dogInteractiveHero: some View {
        VStack(spacing: 10) {
            // Dog Dialogue Bubble
            HStack(spacing: 6) {
                Text(viewModel.currentDogMood.expressionEmoji)
                    .font(.headline)
                
                Text(viewModel.currentDogMood.dialogue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.paddyGreen)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(AppTheme.freshSprout.opacity(0.18))
                    .overlay(
                        Capsule().stroke(AppTheme.freshSprout.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: AppTheme.freshSprout.opacity(0.1), radius: 4, y: 2)
            
            // Interactive Dog Artwork
            Button {
                AppHaptics.tap()
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    isDogTapped = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        isDogTapped = false
                    }
                }
            } label: {
                DogVectorArtView(
                    dog: viewModel.currentDog,
                    mood: viewModel.currentDogMood,
                    size: 150
                )
                .scaleEffect(isDogTapped ? 1.12 : 1.0)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(LocalizedStringKey("accessibility_dog_artwork"))
            
            // Dog Name & Field Stage Label
            HStack(spacing: 8) {
                Text(viewModel.currentDog.displayName)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                
                Text("·")
                    .foregroundStyle(.secondary)
                
                Text(viewModel.currentFieldStage.stageName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.paddyGreen)
            }
        }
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
            quickAddButton(amount: 250)
            quickAddButton(amount: 350)
            quickAddButton(amount: 500)
            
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
    
    private func quickAddButton(amount: Double) -> some View {
        Button {
            viewModel.addWater(amountML: amount, drinkType: selectedDrinkType)
        } label: {
            VStack(spacing: 4) {
                Text("+\(Int(amount))")
                    .font(.headline.weight(.black))
                Text(LocalizedStringKey("unit_ml"))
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
        .accessibilityLabel(String.localizedStringWithFormat(String(localized: "accessibility_quick_add_format"), Int(amount)))
        .accessibilityIdentifier("quick_add_\(Int(amount))")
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
                            let drink = DrinkCatalog.drink(for: record.drinkTypeID)
                            HStack(spacing: 8) {
                                Image(systemName: drink.icon)
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: drink.colorHex))
                                
                                Text(drink.displayName)
                                    .font(.caption.weight(.medium))
                                
                                Spacer()
                                
                                Text(record.timestamp, format: .dateTime.hour().minute())
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                
                                Text("+\(Int(record.amountML)) \(String(localized: "unit_ml"))")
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
                    Image(systemName: "crown.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(AppTheme.riceGold)
                    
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
    
    // MARK: - Water Added Toast
    
    @ViewBuilder
    private var waterAddedToast: some View {
        if viewModel.showAddSuccessAnimation {
            VStack {
                Spacer()
                
                HStack(spacing: 8) {
                    Image(systemName: "drop.fill")
                        .font(.headline)
                        .foregroundStyle(.white)
                    
                    Text(String.localizedStringWithFormat(String(localized: "home_water_added_toast_format"), Int(viewModel.lastAddedAmount)))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(AppTheme.waterBlue)
                        .shadow(color: AppTheme.waterBlue.opacity(0.4), radius: 8, y: 4)
                )
                .padding(.bottom, 24)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
    
    private var todayDateFormatted: String {
        Date.now.formatted(.dateTime.month().day().weekday(.wide))
    }
}
