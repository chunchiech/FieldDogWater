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
    @Environment(\.dismiss) private var dismiss
    
    @State private var showGoalCalculator = false
    @State private var showCustomDrinkEditor = false
    @State private var showPaywall = false
    @State private var showPrivacyPolicy = false
    @State private var showResetDataAlert = false
    @State private var showHistoryView = false
    @State private var showStatisticsView = false
    @State private var showChallengesView = false
    @State private var showAchievementsView = false
    @State private var restoreAlertMessage = ""
    @State private var showRestoreAlert = false
    @State private var showRecalculateAlert = false
    @State private var recalculatedGoalCandidate: Double = 2000.0
    
    public var body: some View {
        NavigationStack {
            Form {
                // MARK: - Section 1: Premium Status Banner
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
                
                // MARK: - Section 2: Hydration Reminders & Quiet Hours
                Section(header: Text(LocalizedStringKey("reminder_section_title"))) {
                    // Toggle with Dog Companion Preview
                    HStack(spacing: 12) {
                        Image("DogReminderAlarm")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(LocalizedStringKey("reminder_enable_label"))
                                .font(.subheadline.weight(.semibold))
                            Text(notificationManager.nextReminderFormatted)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        Spacer()
                        
                        Toggle("", isOn: Binding(
                            get: { notificationManager.notificationsEnabled },
                            set: { newVal in
                                notificationManager.notificationsEnabled = newVal
                                viewModel.setNotificationsEnabled(newVal)
                                if newVal {
                                    Task {
                                        _ = await notificationManager.requestAuthorization()
                                        await notificationManager.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
                                    }
                                } else {
                                    notificationManager.cancelAllReminders()
                                }
                            }
                        ))
                        .labelsHidden()
                        .accessibilityIdentifier("reminder_toggle")
                    }
                    .padding(.vertical, 2)
                    
                    if notificationManager.notificationsEnabled {
                        // Start Time
                        DatePicker(
                            LocalizedStringKey("reminder_start_label"),
                            selection: $notificationManager.startTime,
                            displayedComponents: .hourAndMinute
                        )
                        .accessibilityIdentifier("reminder_start")
                        .onChange(of: notificationManager.startTime) { _, _ in
                            Task {
                                await notificationManager.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
                            }
                        }
                        
                        // End Time
                        DatePicker(
                            LocalizedStringKey("reminder_end_label"),
                            selection: $notificationManager.endTime,
                            displayedComponents: .hourAndMinute
                        )
                        .accessibilityIdentifier("reminder_end")
                        .onChange(of: notificationManager.endTime) { _, _ in
                            Task {
                                await notificationManager.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
                            }
                        }
                        
                        // Reminder Interval Picker
                        Picker(LocalizedStringKey("reminder_interval_label"), selection: Binding(
                            get: {
                                notificationManager.intervalMinutes
                            },
                            set: { newVal in
                                notificationManager.intervalMinutes = newVal
                                Task {
                                    await notificationManager.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
                                }
                            }
                        )) {
                            ForEach(ReminderInterval.allCases) { interval in
                                Text(interval.title).tag(interval.rawValue)
                            }
                        }
                        .accessibilityIdentifier("reminder_interval")
                        
                        // Next Reminder Preview Pill
                        HStack {
                            Image(systemName: "clock.badge.checkmark.fill")
                                .foregroundStyle(AppTheme.riceGold)
                            Text(LocalizedStringKey("reminder_next_title"))
                            Spacer()
                            Text(notificationManager.nextReminderFormatted)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        // Quiet Hours Toggle
                        Toggle(LocalizedStringKey("reminder_quiet_hours_label"), isOn: $notificationManager.quietHoursEnabled)
                            .onChange(of: notificationManager.quietHoursEnabled) { _, _ in
                                Task {
                                    await notificationManager.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
                                }
                            }
                        
                        if notificationManager.quietHoursEnabled {
                            DatePicker(
                                LocalizedStringKey("reminder_quiet_start_label"),
                                selection: $notificationManager.quietHoursStart,
                                displayedComponents: .hourAndMinute
                            )
                            .onChange(of: notificationManager.quietHoursStart) { _, _ in
                                Task {
                                    await notificationManager.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
                                }
                            }
                            
                            DatePicker(
                                LocalizedStringKey("reminder_quiet_end_label"),
                                selection: $notificationManager.quietHoursEnd,
                                displayedComponents: .hourAndMinute
                            )
                            .onChange(of: notificationManager.quietHoursEnd) { _, _ in
                                Task {
                                    await notificationManager.scheduleAllReminders(dogName: viewModel.currentDog.displayName)
                                }
                            }
                        }
                        
                        // Recommended intake per reminder
                        HStack {
                            Text(LocalizedStringKey("reminder_recommended_amount_label"))
                            Spacer()
                            Text(viewModel.formatVolume(ml: notificationManager.recommendedIntakeML))
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.waterBlue)
                        }
                    }
                }
                
                // MARK: - Section 3: Personalization & Units
                Section(header: Text(LocalizedStringKey("settings_personal_profile"))) {
                    // Volume Unit Picker
                    Picker(LocalizedStringKey("settings_volume_unit"), selection: Binding(
                        get: { viewModel.volumeUnit },
                        set: { newUnit in
                            viewModel.updateVolumeUnit(newUnit)
                        }
                    )) {
                        ForEach(VolumeUnit.allCases) { unit in
                            Text(unit.displayName).tag(unit)
                        }
                    }
                    .accessibilityIdentifier("settings_volume_unit_picker")
                    
                    // Daily Goal Display
                    HStack {
                        Text(LocalizedStringKey("settings_daily_goal_label"))
                        Spacer()
                        Text(viewModel.formatVolume(ml: viewModel.dailyGoalML))
                            .font(.headline.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                    }
                    
                    // Weight
                    HStack {
                        Text(LocalizedStringKey("settings_weight_label"))
                        Spacer()
                        Text(viewModel.weightUnit.format(kg: viewModel.weightKg))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                    
                    // Activity Level
                    Picker(LocalizedStringKey("settings_activity_label"), selection: Binding(
                        get: { viewModel.activityLevel },
                        set: { newLevel in
                            viewModel.activityLevel = newLevel
                        }
                    )) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }
                    
                    // Recalculate Personalized Goal Button
                    Button {
                        AppHaptics.tap()
                        recalculatedGoalCandidate = viewModel.recalculateRecommendedGoal()
                        showRecalculateAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .foregroundStyle(AppTheme.waterBlue)
                            Text(LocalizedStringKey("settings_recalculate_goal"))
                                .foregroundStyle(.primary)
                            Spacer()
                        }
                    }
                    
                    // Detailed Calculator Sheet Button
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
                
                // MARK: - Section 4: Data & Records Hub
                Section(header: Text(LocalizedStringKey("settings_section_data_hub"))) {
                    // History Records
                    Button {
                        AppHaptics.tap()
                        showHistoryView = true
                    } label: {
                        HStack {
                            Image(systemName: "list.bullet.clipboard.fill")
                                .foregroundStyle(AppTheme.waterBlue)
                            Text(LocalizedStringKey("settings_history_link"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Text("\(viewModel.allRecords.count)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    // Statistics & Charts
                    Button {
                        AppHaptics.tap()
                        showStatisticsView = true
                    } label: {
                        HStack {
                            Image(systemName: "chart.xyaxis.line")
                                .foregroundStyle(AppTheme.freshSprout)
                            Text(LocalizedStringKey("settings_stats_link"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    // Challenges
                    Button {
                        AppHaptics.tap()
                        showChallengesView = true
                    } label: {
                        HStack {
                            Image(systemName: "flag.checkered")
                                .foregroundStyle(AppTheme.riceGold)
                            Text(LocalizedStringKey("settings_challenges_link"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    // Achievements
                    Button {
                        AppHaptics.tap()
                        showAchievementsView = true
                    } label: {
                        HStack {
                            Image(systemName: "medal.fill")
                                .foregroundStyle(Color.purple)
                            Text(LocalizedStringKey("settings_achievements_link"))
                                .foregroundStyle(.primary)
                            Spacer()
                            Text("\(viewModel.unlockedAchievements.count)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                
                // MARK: - Section 5: Custom Drinks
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
                
                // MARK: - Section 6: Data & Privacy Management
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
                
                // MARK: - Section 7: About & Legal
                Section(header: Text(LocalizedStringKey("settings_section_about"))) {
                    HStack {
                        Text(LocalizedStringKey("settings_version_label"))
                        Spacer()
                        Text("1.0.0 (Build 1)")
                            .foregroundStyle(.secondary)
                    }
                    
                    Button {
                        Task {
                            await storeManager.restorePurchases()
                            if storeManager.isPremiumUnlocked {
                                restoreAlertMessage = String(localized: "paywall_restore_success", defaultValue: "PRO access restored successfully!")
                            } else {
                                restoreAlertMessage = String(localized: "paywall_restore_none", defaultValue: "No valid purchase or subscription found.")
                            }
                            showRestoreAlert = true
                        }
                    } label: {
                        HStack {
                            Image(systemName: "arrow.clockwise.circle.fill")
                                .foregroundStyle(AppTheme.riceGold)
                            Text(LocalizedStringKey("paywall_restore_button"))
                                .foregroundStyle(.primary)
                            Spacer()
                        }
                    }
                    .accessibilityIdentifier("settings_restore_button")
                    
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
                    
                    Link(destination: URL(string: "https://chunchiech.github.io/FieldDogWater-Support/terms.html")!) {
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
            .navigationTitle(LocalizedStringKey("tab_mine"))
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
            .sheet(isPresented: $showHistoryView) {
                NavigationStack {
                    HistoryListView(viewModel: viewModel)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(LocalizedStringKey("btn_close")) { showHistoryView = false }
                            }
                        }
                }
            }
            .sheet(isPresented: $showStatisticsView) {
                NavigationStack {
                    StatisticsView(viewModel: viewModel)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(LocalizedStringKey("btn_close")) { showStatisticsView = false }
                            }
                        }
                }
            }
            .sheet(isPresented: $showChallengesView) {
                NavigationStack {
                    ChallengesView(viewModel: viewModel)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(LocalizedStringKey("btn_close")) { showChallengesView = false }
                            }
                        }
                }
            }
            .sheet(isPresented: $showAchievementsView) {
                NavigationStack {
                    AchievementsView(viewModel: viewModel)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(LocalizedStringKey("btn_close")) { showAchievementsView = false }
                            }
                        }
                }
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
            .alert(LocalizedStringKey("paywall_restore_button"), isPresented: $showRestoreAlert) {
                Button(LocalizedStringKey("btn_done"), role: .cancel) { }
            } message: {
                Text(restoreAlertMessage)
            }
            .alert(LocalizedStringKey("settings_recalculate_alert_title"), isPresented: $showRecalculateAlert) {
                Button(LocalizedStringKey("btn_cancel"), role: .cancel) { }
                Button(LocalizedStringKey("settings_apply_goal")) {
                    AppHaptics.tap()
                    viewModel.updateDailyGoal(recalculatedGoalCandidate)
                }
            } message: {
                Text(String.localizedStringWithFormat(String(localized: "settings_recalculate_alert_message", defaultValue: "Based on your weight and activity level, your recommended daily goal is %@. Would you like to apply this goal?"), viewModel.formatVolume(ml: recalculatedGoalCandidate)))
            }
        }
        .accessibilityIdentifier("Settings")
    }
}
