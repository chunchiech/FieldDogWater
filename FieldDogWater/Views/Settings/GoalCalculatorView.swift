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
    
    @State private var selectedWeightUnit: WeightUnit
    @State private var weightValue: Double
    @State private var selectedActivity: ActivityLevel
    @State private var customGoalML: Double
    @State private var useManualOverride: Bool = false
    
    public init(viewModel: HydrationViewModel) {
        self.viewModel = viewModel
        let unit = viewModel.weightUnit
        _selectedWeightUnit = State(initialValue: unit)
        _weightValue = State(initialValue: unit.fromKg(viewModel.weightKg))
        _selectedActivity = State(initialValue: viewModel.activityLevel)
        _customGoalML = State(initialValue: viewModel.dailyGoalML)
    }
    
    private var weightInKg: Double {
        selectedWeightUnit.toKg(weightValue)
    }
    
    public var body: some View {
        NavigationStack {
            Form {
                // Calculation inputs
                Section(header: Text(LocalizedStringKey("onboarding_step1_subtitle"))) {
                    // Unit Segmented Picker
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
                    }
                    
                    HStack {
                        Text(LocalizedStringKey("calculator_weight_label"))
                        Spacer()
                        Text("\(Int(weightValue)) \(selectedWeightUnit.symbol)")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                    }
                    
                    if selectedWeightUnit == .kg {
                        Slider(value: $weightValue, in: 30...180, step: 1)
                            .tint(AppTheme.waterBlue)
                    } else {
                        Slider(value: $weightValue, in: 66...400, step: 1)
                            .tint(AppTheme.waterBlue)
                    }
                    
                    Picker(LocalizedStringKey("calculator_activity_label"), selection: $selectedActivity) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.title).tag(level)
                        }
                    }
                }
                
                // Recommended intake output
                Section(header: Text(LocalizedStringKey("calculator_estimated_result"))) {
                    let calculated = HydrationCalculator.estimateDailyGoal(weightKg: weightInKg, activity: selectedActivity)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(LocalizedStringKey("onboarding_recommended_goal"))
                                .font(.subheadline)
                            Spacer()
                            Text(viewModel.formatVolume(ml: calculated))
                                .font(.title3.weight(.black))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        Toggle(LocalizedStringKey("home_btn_custom"), isOn: $useManualOverride)
                        
                        if useManualOverride {
                            HStack {
                                Text(viewModel.formatVolume(ml: customGoalML))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(AppTheme.waterBlue)
                                Spacer()
                            }
                            Slider(value: $customGoalML, in: 1000...4500, step: 50)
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
                        let target = useManualOverride ? customGoalML : HydrationCalculator.estimateDailyGoal(weightKg: weightInKg, activity: selectedActivity)
                        viewModel.updateWeight(value: weightValue, unit: selectedWeightUnit)
                        viewModel.activityLevel = selectedActivity
                        viewModel.updateDailyGoal(target)
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.paddyGreen)
                }
            }
        }
    }
}
