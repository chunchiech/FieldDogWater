//
//  OnboardingFlowView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct OnboardingFlowView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @State private var currentStep: Int = 0
    
    // Step 1: Weight & Sex
    @State private var selectedWeightUnit: WeightUnit = .kg
    @State private var weightValue: Double = 60.0
    @State private var selectedSex: BiologicalSex = .unspecified
    
    // Step 2: Activity Level
    @State private var selectedActivity: ActivityLevel = .moderate
    
    // Step 3: Personalized Goal & Notifications
    @State private var calculatedGoalML: Double = 2100.0
    @State private var isEditingGoal: Bool = false
    @State private var enableNotifications: Bool = true
    
    public init(viewModel: HydrationViewModel) {
        self.viewModel = viewModel
        let defaultUnit = WeightUnit.defaultUnit
        _selectedWeightUnit = State(initialValue: defaultUnit)
        if defaultUnit == .lbs {
            _weightValue = State(initialValue: 132.0)
        } else {
            _weightValue = State(initialValue: 60.0)
        }
    }
    
    private var weightInKg: Double {
        selectedWeightUnit.toKg(weightValue)
    }
    
    public var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Progress indicator & Skip button
                topNavigationBar
                    .padding(.horizontal, 24)
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                
                // Step Content
                TabView(selection: $currentStep) {
                    step1WeightView.tag(0)
                    step2ActivityView.tag(1)
                    step3GoalView.tag(2)
                    step4DogUnlockRulesView.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.35, dampingFraction: 0.8), value: currentStep)
                
                // Bottom Actions
                bottomActionBar
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
            }
        }
        .onAppear {
            updateCalculatedGoal()
        }
    }
    
    // MARK: - Top Navigation Bar
    
    private var topNavigationBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 6) {
                ForEach(0..<4) { step in
                    Capsule()
                        .fill(step <= currentStep ? AppTheme.paddyGreen : Color(uiColor: .tertiarySystemFill))
                        .frame(height: 4)
                }
            }
            
            Button {
                AppHaptics.tap()
                finishWithDefaultGoal()
            } label: {
                Text(LocalizedStringKey("btn_skip"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .accessibilityIdentifier("onboarding_skip_button")
        }
    }
    
    // MARK: - Step 1: Weight & Biological Sex
    
    private var step1WeightView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Wang Chai Avatar Header
                Image("DogOnboardingWelcome")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 110, height: 110)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .shadow(color: Color.black.opacity(0.1), radius: 8, y: 4)
                
                // Titles
                VStack(spacing: 6) {
                    Text(LocalizedStringKey("onboarding_step1_title"))
                        .font(.title2.weight(.black))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.primary)
                    
                    Text(LocalizedStringKey("onboarding_step1_subtitle"))
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                }
                
                // Weight Input Card
                VStack(spacing: 16) {
                    // Unit Segmented Picker (kg / lbs)
                    Picker("", selection: $selectedWeightUnit) {
                        ForEach(WeightUnit.allCases) { unit in
                            Text(unit.displayName).tag(unit)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedWeightUnit) { oldUnit, newUnit in
                        if oldUnit == .kg && newUnit == .lbs {
                            weightValue = (weightValue * WeightUnit.kgToLbsFactor).rounded()
                        } else if oldUnit == .lbs && newUnit == .kg {
                            weightValue = (weightValue * WeightUnit.lbsToKgFactor).rounded()
                        }
                        updateCalculatedGoal()
                    }
                    
                    // Large Weight Display & Stepper
                    HStack(spacing: 16) {
                        Button {
                            AppHaptics.tap()
                            if selectedWeightUnit == .kg {
                                weightValue = max(30.0, weightValue - 1.0)
                            } else {
                                weightValue = max(66.0, weightValue - 2.0)
                            }
                            updateCalculatedGoal()
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(AppTheme.waterBlue)
                        }
                        
                        Spacer()
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(Int(weightValue))")
                                .font(.system(size: 46, weight: .black, design: .rounded))
                                .foregroundStyle(.primary)
                            Text(selectedWeightUnit.symbol)
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        Button {
                            AppHaptics.tap()
                            if selectedWeightUnit == .kg {
                                weightValue = min(200.0, weightValue + 1.0)
                            } else {
                                weightValue = min(440.0, weightValue + 2.0)
                            }
                            updateCalculatedGoal()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 34))
                                .foregroundStyle(AppTheme.waterBlue)
                        }
                    }
                    .padding(.horizontal, 8)
                    
                    // Slider
                    if selectedWeightUnit == .kg {
                        Slider(value: $weightValue, in: 30...180, step: 1)
                            .tint(AppTheme.waterBlue)
                            .onChange(of: weightValue) { _, _ in updateCalculatedGoal() }
                    } else {
                        Slider(value: $weightValue, in: 66...400, step: 1)
                            .tint(AppTheme.waterBlue)
                            .onChange(of: weightValue) { _, _ in updateCalculatedGoal() }
                    }
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(AppTheme.cardSurface)
                        .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
                )
                .padding(.horizontal, 24)
                
                // Optional Biological Sex Section
                VStack(alignment: .leading, spacing: 10) {
                    Text(LocalizedStringKey("onboarding_sex_label"))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                    
                    Picker("", selection: $selectedSex) {
                        ForEach(BiologicalSex.allCases) { sex in
                            Text(sex.title).tag(sex)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                .padding(.horizontal, 24)
                
                // Secondary Action: Use Default Goal
                Button {
                    AppHaptics.tap()
                    finishWithDefaultGoal()
                } label: {
                    Text(LocalizedStringKey("onboarding_use_default_goal"))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(AppTheme.waterBlue)
                        .underline()
                }
                .padding(.top, 4)
                .padding(.bottom, 12)
            }
            .padding(.top, 8)
        }
    }
    
    // MARK: - Step 2: Activity Level
    
    private var step2ActivityView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 6) {
                    Text(LocalizedStringKey("onboarding_step2_title"))
                        .font(.title2.weight(.black))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.primary)
                    
                    Text(LocalizedStringKey("onboarding_step2_subtitle"))
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                }
                .padding(.top, 12)
                
                // Activity Options (3 Cards)
                VStack(spacing: 14) {
                    activityOptionCard(
                        level: .sedentary,
                        icon: "chair.lounge.fill",
                        iconColor: AppTheme.riceGold
                    )
                    
                    activityOptionCard(
                        level: .moderate,
                        icon: "figure.walk",
                        iconColor: AppTheme.waterBlue
                    )
                    
                    activityOptionCard(
                        level: .veryActive,
                        icon: "figure.run",
                        iconColor: AppTheme.paddyGreen
                    )
                }
                .padding(.horizontal, 24)
            }
        }
    }
    
    private func activityOptionCard(level: ActivityLevel, icon: String, iconColor: Color) -> some View {
        let isSelected = selectedActivity == level
        
        return Button {
            AppHaptics.tap()
            selectedActivity = level
            updateCalculatedGoal()
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(iconColor)
                }
                
                VStack(alignment: .leading, spacing: 3) {
                    HStack {
                        Text(level.title)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                        
                        Spacer()
                        
                        Text(level.badgeFactorText)
                            .font(.caption2.weight(.bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(isSelected ? AppTheme.paddyGreen.opacity(0.15) : Color(uiColor: .tertiarySystemFill))
                            )
                            .foregroundStyle(isSelected ? AppTheme.paddyGreen : .secondary)
                    }
                    
                    Text(level.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.03), radius: 6, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(isSelected ? AppTheme.paddyGreen : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Step 3: Personalized Goal & Notifications
    
    private var step3GoalView: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                // 3D Wang Chai Visual
                DogVisualView(
                    dog: DogCatalog.littleWhiteDog,
                    mood: .fullyHydrated,
                    size: 75,
                    isAnimated: true
                )
                
                // Titles
                VStack(spacing: 6) {
                    Text(LocalizedStringKey("onboarding_step3_title"))
                        .font(.title2.weight(.black))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.primary)
                    
                    Text(LocalizedStringKey("onboarding_step3_message"))
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 20)
                }
                
                // Goal Card with inline edit / stepper
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(LocalizedStringKey("onboarding_recommended_goal"))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            
                            Text(viewModel.formatVolume(ml: calculatedGoalML))
                                .font(.system(size: 38, weight: .black, design: .rounded))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        Spacer()
                        
                        Button {
                            AppHaptics.tap()
                            withAnimation {
                                isEditingGoal.toggle()
                            }
                        } label: {
                            Image(systemName: isEditingGoal ? "checkmark.circle.fill" : "pencil.circle.fill")
                                .font(.system(size: 30))
                                .foregroundStyle(AppTheme.waterBlue)
                        }
                    }
                    
                    if isEditingGoal {
                        Divider()
                        
                        VStack(spacing: 8) {
                            HStack {
                                Text(LocalizedStringKey("home_btn_custom"))
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text(viewModel.formatVolume(ml: calculatedGoalML))
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(AppTheme.waterBlue)
                            }
                            
                            Slider(value: $calculatedGoalML, in: 1000...4500, step: 50)
                                .tint(AppTheme.paddyGreen)
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(18)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(AppTheme.cardSurface)
                        .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
                )
                .padding(.horizontal, 24)
                
                // Notifications Card
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 14) {
                        Image("DogReminderAlarm")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text(LocalizedStringKey("onboarding_notifications_title"))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                            
                            Text(LocalizedStringKey("onboarding_notifications_subtitle"))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: $enableNotifications)
                            .labelsHidden()
                            .tint(AppTheme.paddyGreen)
                    }
                    
                    Text(LocalizedStringKey("onboarding_notifications_settings_hint"))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 2)
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(AppTheme.cardSurface)
                        .shadow(color: Color.black.opacity(0.03), radius: 6, y: 2)
                )
                .padding(.horizontal, 24)
            }
            .padding(.top, 4)
        }
    }
    
    // MARK: - Step 4: Pastoral Dog Unlock Rules
    
    private var step4DogUnlockRulesView: some View {
        ScrollView(showsIndicators: false) {
            DogUnlockRulesContentView()
                .padding(.bottom, 24)
        }
        .accessibilityIdentifier("onboarding_step4_dog_rules")
    }
    
    // MARK: - Bottom Action Bar
    
    private var bottomActionBar: some View {
        HStack {
            if currentStep > 0 {
                Button {
                    AppHaptics.tap()
                    withAnimation {
                        currentStep -= 1
                    }
                } label: {
                    Text(LocalizedStringKey("btn_back"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                }
            }
            
            Spacer()
            
            Button {
                handlePrimaryAction()
            } label: {
                HStack(spacing: 8) {
                    Text(currentStep == 3 ? LocalizedStringKey("onboarding_cta_start") : LocalizedStringKey("btn_next"))
                        .font(.headline.weight(.bold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppTheme.paddyGradient)
                        .shadow(color: AppTheme.paddyGreen.opacity(0.3), radius: 6, y: 3)
                )
            }
            .accessibilityIdentifier("onboarding_primary_button")
        }
    }
    
    // MARK: - Calculation & Actions
    
    private func updateCalculatedGoal() {
        let kg = selectedWeightUnit.toKg(weightValue)
        let estimated = HydrationCalculator.estimateDailyGoal(weightKg: kg, activity: selectedActivity)
        calculatedGoalML = estimated
    }
    
    private func handlePrimaryAction() {
        AppHaptics.tap()
        if currentStep < 3 {
            withAnimation {
                currentStep += 1
            }
        } else {
            completeOnboardingFlow()
        }
    }
    
    private func finishWithDefaultGoal() {
        let defaultGoal = HydrationCalculator.defaultDailyGoalML
        viewModel.updateDailyGoal(defaultGoal)
        viewModel.updateWeight(value: 60.0, unit: .kg)
        viewModel.activityLevel = .moderate
        viewModel.biologicalSex = .unspecified
        viewModel.completeOnboarding()
    }
    
    private func completeOnboardingFlow() {
        viewModel.updateDailyGoal(calculatedGoalML)
        viewModel.updateWeight(value: weightValue, unit: selectedWeightUnit)
        viewModel.activityLevel = selectedActivity
        viewModel.biologicalSex = selectedSex
        viewModel.completeOnboarding()
        
        if enableNotifications {
            Task {
                _ = await NotificationManager.shared.requestAuthorization()
                await NotificationManager.shared.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
            }
        }
    }
}
