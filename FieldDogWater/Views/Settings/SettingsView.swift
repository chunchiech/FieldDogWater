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
    @State private var showPrivacyPolicy = false
    @State private var showResetDataAlert = false
    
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
                                    Text(storeManager.isPremiumUnlocked ? LocalizedStringKey("settings_pro_active") : LocalizedStringKey("settings_pro_upgrade"))
                                        .font(.headline.weight(.bold))
                                        .foregroundStyle(.primary)
                                    
                                    if storeManager.isPremiumUnlocked {
                                        PremiumBadge()
                                    }
                                }
                                
                                Text(LocalizedStringKey("settings_pro_desc"))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .accessibilityIdentifier("settings_upgrade_pro_button")
                }
                
                // Section 2: Daily Hydration Goal
                Section(header: Text(LocalizedStringKey("settings_section_goal"))) {
                    HStack {
                        Text(LocalizedStringKey("settings_daily_goal_label"))
                        Spacer()
                        Text("\(Int(viewModel.dailyGoalML)) \(String(localized: "unit_ml"))")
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
                            Text(LocalizedStringKey("settings_calculator_button"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                // Section 3: Reminders & Notifications
                Section(header: Text(LocalizedStringKey("settings_section_notifications"))) {
                    Toggle(LocalizedStringKey("settings_enable_notifications"), isOn: Binding(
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
                Section(header: Text(LocalizedStringKey("settings_section_health"))) {
                    Toggle(LocalizedStringKey("settings_enable_healthkit"), isOn: Binding(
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
                }
                
                // Section 5: Custom Drinks
                Section(header: Text(LocalizedStringKey("settings_section_customization"))) {
                    if viewModel.customDrinks.isEmpty {
                        Text(LocalizedStringKey("custom_drink_empty_list"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.customDrinks) { drink in
                            HStack {
                                Image(systemName: drink.icon)
                                    .foregroundStyle(AppTheme.waterBlue)
                                Text(drink.name)
                                Spacer()
                                Text("\(Int(drink.hydrationCoefficient * 100))%")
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
                            Text(LocalizedStringKey("custom_drink_add_title"))
                                .foregroundStyle(.primary)
                            if !storeManager.isPremiumUnlocked {
                                Spacer()
                                PremiumBadge()
                            }
                        }
                    }
                }
                
                // Section 6: Data & Privacy Management
                Section(header: Text(LocalizedStringKey("settings_section_data_management")), footer: Text(LocalizedStringKey("settings_reset_data_footer")).font(.caption2)) {
                    Button(role: .destructive) {
                        showResetDataAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "trash.fill")
                                .foregroundStyle(Color.red)
                            Text(LocalizedStringKey("settings_reset_data_button"))
                                .foregroundStyle(Color.red)
                        }
                    }
                }
                
                // Section 7: About & Privacy
                Section(header: Text(LocalizedStringKey("settings_section_about"))) {
                    HStack {
                        Text(LocalizedStringKey("settings_version_label"))
                        Spacer()
                        Text("1.0.0 (Build 1)")
                            .foregroundStyle(.secondary)
                    }
                    
                    Button {
                        showPrivacyPolicy = true
                    } label: {
                        HStack {
                            Image(systemName: "hand.raised.fill")
                                .foregroundStyle(AppTheme.paddyGreen)
                            Text(LocalizedStringKey("settings_privacy_policy"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Link(destination: URL(string: "https://fielddogwater.app/terms")!) {
                        HStack {
                            Image(systemName: "doc.text.fill")
                                .foregroundStyle(AppTheme.waterBlue)
                            Text(LocalizedStringKey("settings_terms_of_service"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(LocalizedStringKey("settings_nav_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(LocalizedStringKey("btn_done")) { dismiss() }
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
            .sheet(isPresented: $showPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .alert(LocalizedStringKey("settings_reset_data_confirm_title"), isPresented: $showResetDataAlert) {
                Button(LocalizedStringKey("btn_cancel"), role: .cancel) { }
                Button(LocalizedStringKey("settings_reset_data_button"), role: .destructive) {
                    AppHaptics.warning()
                    viewModel.resetAllLocalData()
                }
            } message: {
                Text(LocalizedStringKey("settings_reset_data_confirm_message"))
            }
        }
    }
}
