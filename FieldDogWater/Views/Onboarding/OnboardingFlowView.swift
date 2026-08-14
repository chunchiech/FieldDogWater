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
                    
                    Button("略過") {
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
                        Button("上一步") {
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
                        Text(currentStep == 4 ? "開始我的田野飲水之旅" : "下一步")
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
            DogVectorArtView(
                dog: DogCatalog.defaultYellowDog,
                mood: .excited,
                size: 170
            )
            
            VStack(spacing: 8) {
                Text("歡迎來到 田野犬喝水")
                    .font(.title.weight(.black))
                    .foregroundStyle(.primary)
                
                Text("喝下一杯水 · 狗狗更開心 · 田野更豐收")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.paddyGreen)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                onboardingFeatureRow(icon: "drop.fill", color: AppTheme.waterBlue, title: "輕鬆打卡", desc: "簡單一按記錄飲水，建立每日喝水好習慣")
                onboardingFeatureRow(icon: "dog.fill", color: AppTheme.dogYellow, title: "可愛陪伴", desc: "100+ 原創中華田園犬，隨喝水進度變換心情")
                onboardingFeatureRow(icon: "leaf.fill", color: AppTheme.freshSprout, title: "田野成長", desc: "荒地變青田，四季豐收等你解鎖")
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
                Text("設定你的每日飲水目標")
                    .font(.title2.weight(.black))
                Text("根據體重與活動量為你量身估算")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            VStack(spacing: 16) {
                HStack {
                    Text("體重")
                    Spacer()
                    Text("\(Int(weightKg)) kg")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(AppTheme.waterBlue)
                }
                
                Slider(value: $weightKg, in: 35...130, step: 1)
                    .tint(AppTheme.waterBlue)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("日常活動程度")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Picker("活動量", selection: $selectedActivity) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                let target = HydrationCalculator.estimateDailyGoal(weightKg: weightKg, activity: selectedActivity)
                
                Divider()
                
                HStack {
                    Text("推薦每日飲水目標")
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text("\(Int(target)) ml")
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
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppTheme.riceGold)
            
            VStack(spacing: 4) {
                Text("貼心的田園小狗提醒")
                    .font(.title2.weight(.black))
                Text("在適當時間送上溫暖打卡提醒，絕不打擾")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            VStack(alignment: .leading, spacing: 14) {
                reminderSampleCard(time: "08:30", text: "🐾 汪～早安！喝杯溫開水喚醒身體吧！")
                reminderSampleCard(time: "14:00", text: "🌾 主人，工作辛苦了，喝口水休息一下～")
                reminderSampleCard(time: "19:00", text: "🐕 汪！今天目標快達成囉，快來田裡走走！")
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
                Text("與 Apple 健康同步")
                    .font(.title2.weight(.black))
                Text("將每次飲水記錄自動同步到健康 App")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                onboardingFeatureRow(icon: "lock.shield.fill", color: AppTheme.freshSprout, title: "100% 隱私安全", desc: "所有健康數據完全保存在本機，絕不上傳任何伺服器")
                onboardingFeatureRow(icon: "arrow.triangle.2.circlepath", color: AppTheme.waterBlue, title: "雙向整合", desc: "自動匯入水分攝取，完整掌握個人身體代謝")
                
                Toggle("啟用 Apple 健康整合", isOn: $enableHealthKit)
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
                Text("選擇你的第一隻田園小狗")
                    .font(.title2.weight(.black))
                Text("它將每天守護你的飲水目標")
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
                                DogVectorArtView(
                                    dog: dog,
                                    mood: .cheerful,
                                    size: 100,
                                    isAnimated: false
                                )
                                
                                Text(dog.name)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.primary)
                                
                                Text(dog.coatColor.rawValue)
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
