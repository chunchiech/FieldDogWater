//
//  QuickAddSheet.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct QuickAddSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    
    @State private var customAmountText: String = "250"
    @State private var selectedDrinkID: String = "water"
    @State private var customNote: String = ""
    @State private var recordDate: Date = Date()
    @State private var selectedCategory: DrinkCategory = .water
    
    private let quickPresets: [Double] = [150, 200, 250, 300, 350, 400, 500, 750]
    
    public var body: some View {
        NavigationStack {
            Form {
                // Section 1: Amount Selection
                Section(header: Text("飲水量 (毫升)")) {
                    HStack {
                        TextField("輸入毫升數", text: $customAmountText)
                            .keyboardType(.numberPad)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                        
                        Text("ml")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(quickPresets, id: \.self) { preset in
                                Button {
                                    AppHaptics.tap()
                                    customAmountText = String(Int(preset))
                                } label: {
                                    Text("\(Int(preset)) ml")
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            Capsule()
                                                .fill(customAmountText == String(Int(preset)) ? AppTheme.waterBlue : AppTheme.cardSurface)
                                        )
                                        .foregroundStyle(customAmountText == String(Int(preset)) ? .white : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                // Section 2: Drink Selection
                Section(header: Text("飲品類別")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(DrinkCategory.allCases) { cat in
                                Button {
                                    AppHaptics.tap()
                                    selectedCategory = cat
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: cat.icon)
                                        Text(cat.rawValue)
                                    }
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(selectedCategory == cat ? AppTheme.paddyGreen : AppTheme.cardSurface)
                                    )
                                    .foregroundStyle(selectedCategory == cat ? .white : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    // Available drinks under selected category
                    let categoryDrinks = availableDrinksForCategory(selectedCategory)
                    ForEach(categoryDrinks) { drink in
                        let isSelected = selectedDrinkID == drink.id
                        let isLocked = drink.premiumRequired && !storeManager.isPremiumUnlocked
                        
                        Button {
                            if isLocked {
                                AppHaptics.warning()
                                viewModel.showPaywallSheet = true
                            } else {
                                AppHaptics.tap()
                                selectedDrinkID = drink.id
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: drink.icon)
                                    .font(.title3)
                                    .foregroundStyle(Color(hex: drink.colorHex))
                                    .frame(width: 32)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(drink.name)
                                            .font(.body.weight(isSelected ? .bold : .regular))
                                            .foregroundStyle(.primary)
                                        
                                        if isLocked {
                                            PremiumBadge()
                                        }
                                    }
                                    
                                    Text("補水係數 \(String(format: "%.2f", drink.hydrationCoefficient)) · \(drink.description)")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                
                                Spacer()
                                
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(AppTheme.waterBlue)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // Section 3: Time & Note
                Section(header: Text("記錄時間與備註")) {
                    DatePicker("飲水時間", selection: $recordDate, displayedComponents: [.hourAndMinute, .date])
                    
                    TextField("備註（例如：運動後補水、晨起溫水）", text: $customNote)
                }
            }
            .navigationTitle("記錄飲水")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("確認加入") {
                        saveRecord()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.waterBlue)
                    .accessibilityIdentifier("confirm_quick_add")
                }
            }
        }
    }
    
    private func availableDrinksForCategory(_ cat: DrinkCategory) -> [DrinkType] {
        if cat == .custom {
            return viewModel.customDrinks.map { custom in
                DrinkType(
                    id: custom.id,
                    name: custom.name,
                    englishName: custom.name,
                    icon: custom.icon,
                    category: .custom,
                    hydrationCoefficient: custom.hydrationCoefficient,
                    premiumRequired: false,
                    colorHex: "AB47BC",
                    description: "自訂專屬飲品"
                )
            }
        }
        return DrinkCatalog.allDrinks.filter { $0.category == cat }
    }
    
    private func saveRecord() {
        guard let amount = Double(customAmountText), amount > 0 else {
            dismiss()
            return
        }
        let drink = DrinkCatalog.drink(for: selectedDrinkID)
        let note = customNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : customNote
        viewModel.addWater(
            amountML: amount,
            drinkType: drink,
            note: note,
            timestamp: recordDate
        )
        dismiss()
    }
}
