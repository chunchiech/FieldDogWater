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
                Section(header: Text(LocalizedStringKey("record_amount_label"))) {
                    HStack {
                        TextField("250", text: $customAmountText)
                            .keyboardType(.numberPad)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                        
                        Text(LocalizedStringKey("unit_ml"))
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
                                    Text("\(Int(preset)) \(String(localized: "unit_ml"))")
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
                Section(header: Text(LocalizedStringKey("record_drink_type"))) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(DrinkCategory.allCases) { cat in
                                Button {
                                    AppHaptics.tap()
                                    selectedCategory = cat
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: cat.icon)
                                        Text(cat.title)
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
                                        Text(drink.displayName)
                                            .font(.body.weight(isSelected ? .bold : .regular))
                                            .foregroundStyle(.primary)
                                        
                                        if isLocked {
                                            PremiumBadge()
                                        }
                                    }
                                    
                                    Text(String.localizedStringWithFormat(String(localized: "quick_add_coefficient_format"), drink.hydrationCoefficient, drink.displayDescription))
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
                Section(header: Text(LocalizedStringKey("record_time_label"))) {
                    DatePicker(LocalizedStringKey("record_time_label"), selection: $recordDate, displayedComponents: [.hourAndMinute, .date])
                    
                    TextField(LocalizedStringKey("record_note_placeholder"), text: $customNote)
                }
            }
            .navigationTitle(LocalizedStringKey("quick_add_sheet_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_cancel")) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(LocalizedStringKey("quick_add_confirm_button")) {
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
