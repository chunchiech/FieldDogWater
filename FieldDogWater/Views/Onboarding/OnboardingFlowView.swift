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
    
    @State private var weightKg: Double = 60.0
    @State private var selectedActivity: ActivityLevel = .moderate
    @State private var customGoal: Double = 2000.0
    @State private var selectedDogID: String = DogCatalog.defaultYellowDog.id
    @State private var enableNotifications: Bool = true
    @State private var enableHealthKit: Bool = false
    
    public var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // Top Progress indicator & Skip button
                HStack(spacing: 12) {
                    HStack(spacing: 6) {
                        ForEach(0..<5) { step in
                            Capsule()
                                .fill(step <= currentStep ? AppTheme.paddyGreen : Color(uiColor: .tertiarySystemFill))
                                .frame(height: 4)
                        }
                    }
                    
                    Button(LocalizedStringKey("btn_skip")) {
                        finishOnboarding()
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)
                
                Spacer()
                
                // Step Content
                TabView(selection: $currentStep) {
                    welcomeStep.tag(0)
                    goalSettingStep.tag(1)
                    remindersStep.tag(2)
                    healthKitStep.tag(3)
                    dogSelectStep.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                Spacer()
                
                // Bottom Button
                HStack {
                    if currentStep > 0 {
                        Button(LocalizedStringKey("btn_back")) {
                            withAnimation {
                                currentStep -= 1
                            }
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 16)
                    }
                    
                    Spacer()
                    
                    Button {
                        handleNextStep()
                    } label: {
                        Text(currentStep == 4 ? LocalizedStringKey("onboarding_start_button") : LocalizedStringKey("btn_next"))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppTheme.paddyGradient)
                                    .shadow(color: AppTheme.paddyGreen.opacity(0.3), radius: 6, y: 3)
                            )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
        }
    }
    
    // MARK: - Step 0: Welcome
    
    private var welcomeStep: some View {
        VStack(spacing: 20) {
            Image("DogOnboardingWelcome")
                .resizable()
                .scaledToFit()
                .frame(width: 170, height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: Color.black.opacity(0.12), radius: 10, y: 5)
            
            VStack(spacing: 8) {
                Text(LocalizedStringKey("onboarding_welcome_title"))
                    .font(.title.weight(.black))
                    .foregroundStyle(.primary)
                
                Text(LocalizedStringKey("onboarding_welcome_subtitle"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.paddyGreen)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                onboardingFeatureRow(icon: "drop.fill", color: AppTheme.waterBlue, title: String(localized: "onboarding_feature_track_title"), desc: String(localized: "onboarding_feature_track_desc"))
                onboardingFeatureRow(icon: "dog.fill", color: AppTheme.dogYellow, title: String(localized: "onboarding_feature_dog_title"), desc: String(localized: "onboarding_feature_dog_desc"))
                onboardingFeatureRow(icon: "leaf.fill", color: AppTheme.freshSprout, title: String(localized: "onboarding_feature_field_title"), desc: String(localized: "onboarding_feature_field_desc"))
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(AppTheme.cardSurface)
            )
            .padding(.horizontal, 24)
        }
    }
    
    // MARK: - Step 1: Goal Setting
    
    private var goalSettingStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "scalemass.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.paddyGreen)
            
            VStack(spacing: 4) {
                Text(LocalizedStringKey("onboarding_goal_title"))
                    .font(.title2.weight(.black))
                Text(LocalizedStringKey("onboarding_goal_subtitle"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            VStack(spacing: 16) {
                HStack {
                    Text(LocalizedStringKey("onboarding_weight_label"))
                    Spacer()
                    Text("\(Int(weightKg)) \(String(localized: "unit_kg"))")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AppTheme.waterBlue)
                }
                
                Slider(value: $weightKg, in: 35...130, step: 1)
                    .tint(AppTheme.waterBlue)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(LocalizedStringKey("onboarding_activity_label"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Picker("", selection: $selectedActivity) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                let target = HydrationCalculator.estimateDailyGoal(weightKg: weightKg, activity: selectedActivity)
                
                Divider()
                
                HStack {
                    Text(LocalizedStringKey("onboarding_recommended_goal"))
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text("\(Int(target)) \(String(localized: "unit_ml"))")
                        .font(.title2.weight(.black))
                        .foregroundStyle(AppTheme.paddyGreen)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(AppTheme.cardSurface)
            )
            .padding(.horizontal, 24)
            
            Text(HydrationCalculator.medicalDisclaimer)
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }
    
    // MARK: - Step 2: Reminders
    
    private var remindersStep: some View {
        VStack(spacing: 20) {
            Image("DogReminderAlarm")
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: Color.black.opacity(0.08), radius: 6, y: 3)
            
            VStack(spacing: 4) {
                Text(LocalizedStringKey("onboarding_reminder_title"))
                    .font(.title2.weight(.black))
                Text(LocalizedStringKey("onboarding_reminder_subtitle"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            VStack(alignment: .leading, spacing: 14) {
                reminderSampleCard(time: "08:30", text: String(localized: "notif_morning_body"))
                reminderSampleCard(time: "14:00", text: String(localized: "notif_afternoon_body"))
                reminderSampleCard(time: "19:00", text: String(localized: "notif_evening_body"))
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(AppTheme.cardSurface)
            )
            .padding(.horizontal, 24)
        }
    }
    
    private func reminderSampleCard(time: String, text: String) -> some View {
        HStack(spacing: 12) {
            Text(time)
                .font(.subheadline.weight(.black))
                .foregroundStyle(AppTheme.paddyGreen)
            
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            
            Spacer()
        }
    }
    
    // MARK: - Step 3: HealthKit
    
    private var healthKitStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color.pink)
            
            VStack(spacing: 4) {
                Text(LocalizedStringKey("onboarding_health_title"))
                    .font(.title2.weight(.black))
                Text(LocalizedStringKey("onboarding_health_subtitle"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                onboardingFeatureRow(icon: "lock.shield.fill", color: AppTheme.freshSprout, title: String(localized: "onboarding_privacy_title", defaultValue: "100% 本機隱私"), desc: String(localized: "onboarding_privacy_desc", defaultValue: "所有資料僅儲存在本機裝置"))
                onboardingFeatureRow(icon: "arrow.triangle.2.circlepath", color: AppTheme.waterBlue, title: String(localized: "onboarding_sync_title", defaultValue: "健康數據同步"), desc: String(localized: "onboarding_sync_desc", defaultValue: "與 Apple Health 飲水紀錄同步"))
                
                Toggle(LocalizedStringKey("onboarding_health_enable"), isOn: $enableHealthKit)
                    .padding(.top, 8)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(AppTheme.cardSurface)
            )
            .padding(.horizontal, 24)
        }
    }
    
    // MARK: - Step 4: Dog Selection
    
    private var dogSelectStep: some View {
        VStack(spacing: 16) {
            VStack(spacing: 4) {
                Text(LocalizedStringKey("onboarding_dog_title"))
                    .font(.title2.weight(.black))
                Text(LocalizedStringKey("onboarding_dog_subtitle"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(DogCatalog.freeDogs) { dog in
                        let isSelected = selectedDogID == dog.id
                        Button {
                            AppHaptics.tap()
                            selectedDogID = dog.id
                        } label: {
                            VStack(spacing: 8) {
                                Image(dog.assetImageName)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 90, height: 90)
                                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                    .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)
                                
                                Text(dog.displayName)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.primary)
                                
                                Text(dog.coatColor.title)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .frame(width: 140)
                            .background(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .fill(AppTheme.cardSurface)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 20, style: .continuous)
                                    .stroke(isSelected ? AppTheme.paddyGreen : Color.clear, lineWidth: 2.5)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
            }
        }
    }
    
    private func onboardingFeatureRow(icon: String, color: Color, title: String, desc: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.bold))
                Text(desc)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    private func handleNextStep() {
        AppHaptics.tap()
        if currentStep < 4 {
            withAnimation {
                currentStep += 1
            }
        } else {
            finishOnboarding()
        }
    }
    
    private func finishOnboarding() {
        AppHaptics.tap()
        let finalGoal = HydrationCalculator.estimateDailyGoal(weightKg: weightKg, activity: selectedActivity)
        viewModel.updateDailyGoal(finalGoal)
        viewModel.selectDog(selectedDogID)
        viewModel.setHealthKitEnabled(enableHealthKit)
        viewModel.completeOnboarding()
        
        if enableNotifications {
            Task {
                _ = await NotificationManager.shared.requestAuthorization()
            }
        }
        if enableHealthKit {
            Task {
                _ = await HealthKitManager.shared.requestAuthorization()
            }
        }
    }
}
