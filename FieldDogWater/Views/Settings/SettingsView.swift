//
//  SettingsView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct SettingsView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    @ObservedObject var notificationManager = NotificationManager.shared
    @ObservedObject var healthKitManager = HealthKitManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var showGoalCalculator = false
    @State private var showCustomDrinkEditor = false
    @State private var showPaywall = false
    
    public var body: some View {
        NavigationStack {
            Form {
                // Section 1: Premium Status
                Section {
                    Button {
                        AppHaptics.tap()
                        showPaywall = true
                    } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(AppTheme.premiumGradient)
                                    .frame(width: 44, height: 44)
                                Image(systemName: "crown.fill")
                                    .font(.title3)
                                    .foregroundStyle(.white)
                            }
                            
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(storeManager.isPremiumUnlocked ? "田野犬 PRO 已啟用" : "升級 田野犬 PRO")
                                        .font(.headline.weight(.bold))
                                        .foregroundStyle(.primary)
                                    
                                    if storeManager.isPremiumUnlocked {
                                        PremiumBadge()
                                    }
                                }
                                
                                Text(storeManager.isPremiumUnlocked ? "享受 100+ 狗狗與 20+ 田野全部特權" : "解鎖所有狗狗、田野、自訂飲品與進階統計")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                // Section 2: Daily Hydration Goal
                Section(header: Text("飲水目標")) {
                    HStack {
                        Text("每日目標")
                        Spacer()
                        Text("\(Int(viewModel.dailyGoalML)) ml")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                    }
                    
                    Button {
                        AppHaptics.tap()
                        showGoalCalculator = true
                    } label: {
                        HStack {
                            Image(systemName: "scalemass.fill")
                                .foregroundStyle(AppTheme.paddyGreen)
                            Text("計算個人建議目標 (體重/活動量)")
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                // Section 3: Reminders & Notifications
                Section(header: Text("提醒通知")) {
                    Toggle("開啟每日定時飲水提醒", isOn: Binding(
                        get: { viewModel.userProfile?.notificationsEnabled ?? true },
                        set: { newVal in
                            viewModel.setNotificationsEnabled(newVal)
                            if newVal {
                                Task {
                                    _ = await notificationManager.requestAuthorization()
                                }
                            } else {
                                notificationManager.cancelAllReminders()
                            }
                        }
                    ))
                    
                    if viewModel.userProfile?.notificationsEnabled == true {
                        ForEach(notificationManager.reminderSlots) { slot in
                            HStack {
                                Image(systemName: "clock.fill")
                                    .foregroundStyle(AppTheme.riceGold)
                                Text(slot.timeFormatted)
                                Spacer()
                                Toggle("", isOn: Binding(
                                    get: { slot.isEnabled },
                                    set: { val in
                                        var updated = slot
                                        updated.isEnabled = val
                                        Task {
                                            await notificationManager.updateSlot(slot: updated)
                                        }
                                    }
                                ))
                                .labelsHidden()
                            }
                        }
                    }
                }
                
                // Section 4: Apple Health Integration
                Section(header: Text("Apple 健康 (HealthKit)")) {
                    Toggle("同步至 Apple 健康", isOn: Binding(
                        get: { viewModel.userProfile?.healthKitEnabled ?? false },
                        set: { newVal in
                            if newVal {
                                Task {
                                    let success = await healthKitManager.requestAuthorization()
                                    viewModel.setHealthKitEnabled(success)
                                }
                            } else {
                                viewModel.setHealthKitEnabled(false)
                            }
                        }
                    ))
                    
                    Text("自動將飲水紀錄寫入 Apple 健康 App，完全在裝置端處理，保護個人隱私。")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                
                // Section 5: Custom Drinks
                Section(header: Text("自訂飲品清單")) {
                    if viewModel.customDrinks.isEmpty {
                        Text("尚未建立自訂飲品")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.customDrinks) { drink in
                            HStack {
                                Image(systemName: drink.icon)
                                    .foregroundStyle(AppTheme.waterBlue)
                                Text(drink.name)
                                Spacer()
                                Text("\(Int(drink.hydrationCoefficient * 100))% 補水")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                viewModel.deleteCustomDrink(viewModel.customDrinks[index])
                            }
                        }
                    }
                    
                    Button {
                        if storeManager.isPremiumUnlocked {
                            showCustomDrinkEditor = true
                        } else {
                            AppHaptics.warning()
                            showPaywall = true
                        }
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(AppTheme.paddyGreen)
                            Text("新增自訂飲品")
                                .foregroundStyle(.primary)
                            if !storeManager.isPremiumUnlocked {
                                Spacer()
                                PremiumBadge()
                            }
                        }
                    }
                }
                
                // Section 6: About & Privacy
                Section(header: Text("關於與隱私")) {
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0 (Build 1)")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("隱私保護")
                        Spacer()
                        Text("100% 離線本地運作，無第三方追蹤")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    Link("服務條款", destination: URL(string: "https://fielddogwater.app/terms")!)
                    Link("隱私權條款", destination: URL(string: "https://fielddogwater.app/privacy")!)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .sheet(isPresented: $showGoalCalculator) {
                GoalCalculatorView(viewModel: viewModel)
            }
            .sheet(isPresented: $showCustomDrinkEditor) {
                CustomDrinkEditorView(viewModel: viewModel)
            }
            .sheet(isPresented: $showPaywall) {
                PremiumPaywallView()
            }
        }
    }
}
