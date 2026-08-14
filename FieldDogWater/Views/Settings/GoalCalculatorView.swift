//
//  GoalCalculatorView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct GoalCalculatorView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var weightKg: Double = 60.0
    @State private var selectedActivity: ActivityLevel = .moderate
    @State private var customGoalOverride: Double = 2000.0
    @State private var useManualOverride: Bool = false
    
    public init(viewModel: HydrationViewModel) {
        self.viewModel = viewModel
        _weightKg = State(initialValue: viewModel.userProfile?.weightKg ?? 60.0)
        _customGoalOverride = State(initialValue: viewModel.dailyGoalML)
    }
    
    public var body: some View {
        NavigationStack {
            Form {
                // Calculation inputs
                Section(header: Text(LocalizedStringKey("onboarding_goal_subtitle"))) {
                    HStack {
                        Text(LocalizedStringKey("calculator_weight_label"))
                        Spacer()
                        Text("\(Int(weightKg)) \(String(localized: "unit_kg"))")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                    }
                    
                    Slider(value: $weightKg, in: 35...130, step: 1)
                        .tint(AppTheme.waterBlue)
                    
                    Picker(LocalizedStringKey("calculator_activity_label"), selection: $selectedActivity) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }
                }
                
                // Recommended intake output
                Section(header: Text(LocalizedStringKey("calculator_estimated_result"))) {
                    let calculated = HydrationCalculator.estimateDailyGoal(weightKg: weightKg, activity: selectedActivity)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(LocalizedStringKey("onboarding_recommended_goal"))
                                .font(.subheadline)
                            Spacer()
                            Text("\(Int(calculated)) \(String(localized: "unit_ml"))")
                                .font(.title3.weight(.black))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        Toggle(LocalizedStringKey("home_btn_custom"), isOn: $useManualOverride)
                        
                        if useManualOverride {
                            HStack {
                                Text("\(Int(customGoalOverride)) \(String(localized: "unit_ml"))")
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                            }
                            Slider(value: $customGoalOverride, in: 1000...4500, step: 50)
                                .tint(AppTheme.paddyGreen)
                        }
                    }
                }
                
                // Medical disclaimer
                Section(footer: Text(HydrationCalculator.medicalDisclaimer).font(.caption2)) {
                    HStack(spacing: 8) {
                        Image(systemName: "info.circle.fill")
                            .foregroundStyle(AppTheme.riceGold)
                        Text(LocalizedStringKey("app_tagline"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(LocalizedStringKey("calculator_nav_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(LocalizedStringKey("calculator_apply_button")) {
                        AppHaptics.tap()
                        let target = useManualOverride ? customGoalOverride : HydrationCalculator.estimateDailyGoal(weightKg: weightKg, activity: selectedActivity)
                        viewModel.updateDailyGoal(target)
                        viewModel.userProfile?.weightKg = weightKg
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.paddyGreen)
                }
            }
        }
    }
}
