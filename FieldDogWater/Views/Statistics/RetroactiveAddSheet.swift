//
//  RetroactiveAddSheet.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/23.
//

import SwiftUI

public struct RetroactiveAddSheet: View {
    public let targetDate: Date
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var amountText: String = "250"
    @State private var selectedDrinkID: String = "water"
    @State private var selectedDrink: DrinkType = DrinkCatalog.defaultWater
    @State private var selectedTime: Date
    @State private var note: String = ""
    @State private var selectedCategory: DrinkCategory = .water
    @State private var showLimitAlert: Bool = false
    
    public init(targetDate: Date, viewModel: HydrationViewModel) {
        self.targetDate = targetDate
        self.viewModel = viewModel
        // Default time to 12:00 on the target date
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: targetDate)
        components.hour = 12
        components.minute = 0
        let defaultDate = calendar.date(from: components) ?? targetDate
        _selectedTime = State(initialValue: defaultDate)
        if viewModel.volumeUnit == .flOz {
            _amountText = State(initialValue: "8")
        } else {
            _amountText = State(initialValue: "250")
        }
    }
    
    private var quickPresets: [Double] {
        viewModel.volumeUnit.customSheetPresets
    }
    
    public var body: some View {
        NavigationStack {
            Form {
                // Section 1: Retroactive Info & Allowance
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "calendar.badge.clock")
                            .font(.title2)
                            .foregroundStyle(AppTheme.waterBlue)
                        
                        VStack(alignment: .leading, spacing: 3) {
                            Text(targetDate.formatted(.dateTime.year().month().day().weekday(.wide)))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                            
                            if storeManager.isPremiumUnlocked {
                                HStack(spacing: 4) {
                                    PremiumBadge()
                                    Text(LocalizedStringKey("retroactive_unlimited_badge"))
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(AppTheme.riceGold)
                                }
                            } else {
                                let remaining = viewModel.remainingFreeRetroactiveLogs(for: targetDate)
                                Text(String.localizedStringWithFormat(String(localized: "retroactive_free_quota_label"), remaining))
                                    .font(.caption2.weight(.medium))
                                    .foregroundStyle(remaining > 0 ? AppTheme.paddyGreen : AppTheme.terracotta)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // Section 2: Amount Selection
                Section(header: Text(LocalizedStringKey("record_amount_label"))) {
                    HStack {
                        TextField(viewModel.volumeUnit == .flOz ? "8" : "250", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(AppTheme.waterBlue)
                        
                        Text(viewModel.volumeUnit.symbol)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(quickPresets, id: \.self) { preset in
                                let presetInt = Int(preset)
                                Button {
                                    AppHaptics.tap()
                                    amountText = String(presetInt)
                                } label: {
                                    Text("\(presetInt) \(viewModel.volumeUnit.symbol)")
                                        .font(.subheadline.weight(.medium))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            Capsule()
                                                .fill(amountText == String(presetInt) ? AppTheme.waterBlue : AppTheme.cardSurface)
                                        )
                                        .foregroundStyle(amountText == String(presetInt) ? .white : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                // Section 3: Beverage Selection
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
                                selectedDrink = drink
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
                
                // Section 4: Time & Note
                Section(header: Text(LocalizedStringKey("record_time_label"))) {
                    DatePicker(
                        LocalizedStringKey("record_time_label"),
                        selection: $selectedTime,
                        displayedComponents: .hourAndMinute
                    )
                    
                    TextField(LocalizedStringKey("record_note_placeholder"), text: $note)
                }
            }
            .navigationTitle(LocalizedStringKey("retroactive_sheet_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_cancel")) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(LocalizedStringKey("btn_save")) {
                        handleSave()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.waterBlue)
                    .accessibilityIdentifier("confirm_retroactive_add")
                }
            }
            .alert(LocalizedStringKey("retroactive_limit_reached_title"), isPresented: $showLimitAlert) {
                Button(LocalizedStringKey("paywall_unlock_button")) {
                    viewModel.showPaywallSheet = true
                }
                Button(LocalizedStringKey("btn_confirm"), role: .cancel) { }
            } message: {
                Text(LocalizedStringKey("retroactive_limit_reached_message"))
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
                    hydrationCoefficient: custom.hydrationFactor,
                    premiumRequired: false,
                    colorHex: "AB47BC",
                    description: LocaleHelper.isEnglish ? "Custom Drink" : "自訂專屬飲品",
                    englishDescription: "Custom Drink"
                )
            }
        }
        return DrinkCatalog.allDrinks.filter { $0.category == cat }
    }
    
    private func handleSave() {
        guard let enteredVal = Double(amountText), enteredVal > 0 else {
            dismiss()
            return
        }
        
        let storageAmountML = viewModel.volumeUnit.toML(enteredVal)
        
        let calendar = Calendar.current
        let targetComponents = calendar.dateComponents([.year, .month, .day], from: targetDate)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: selectedTime)
        
        var combinedComponents = DateComponents()
        combinedComponents.year = targetComponents.year
        combinedComponents.month = targetComponents.month
        combinedComponents.day = targetComponents.day
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute
        
        let recordTimestamp = calendar.date(from: combinedComponents) ?? targetDate
        let drink = (selectedDrink.id == selectedDrinkID) ? selectedDrink : viewModel.drink(for: selectedDrinkID)
        let noteText = note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : note
        
        let success = viewModel.addWater(
            amountML: storageAmountML,
            drinkType: drink,
            note: noteText,
            timestamp: recordTimestamp
        )
        
        if success {
            dismiss()
        } else {
            showLimitAlert = true
        }
    }
}
