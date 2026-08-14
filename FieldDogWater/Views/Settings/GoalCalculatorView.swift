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
                Section(header: Text("身體基本數值")) {
                    HStack {
                        Text("體重")
                        Spacer()
                        Text("\(Int(weightKg)) kg")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                    }
                    
                    Slider(value: $weightKg, in: 35...130, step: 1)
                        .tint(AppTheme.waterBlue)
                    
                    Picker("日常活動量", selection: $selectedActivity) {
                        ForEach(ActivityLevel.allCases) { level in
                            Text(level.rawValue).tag(level)
                        }
                    }
                }
                
                // Recommended intake output
                Section(header: Text("建議飲水目標")) {
                    let calculated = HydrationCalculator.estimateDailyGoal(weightKg: weightKg, activity: selectedActivity)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("系統推薦每日補水量")
                                .font(.subheadline)
                            Spacer()
                            Text("\(Int(calculated)) ml")
                                .font(.title3.weight(.black))
                                .foregroundStyle(AppTheme.paddyGreen)
                        }
                        
                        Toggle("自訂手動目標", isOn: $useManualOverride)
                        
                        if useManualOverride {
                            HStack {
                                Text("自訂目標：\(Int(customGoalOverride)) ml")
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
                        Text("溫馨提醒：本計算為生活通用參考估算，並非醫療建議。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("飲水目標計算器")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("套用目標") {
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
