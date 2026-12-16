//
//  CustomDrinkEditorView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct CustomDrinkEditorView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String = ""
    @State private var selectedCategory: DrinkCategory = .tea
    @State private var selectedIcon: String = "cup.and.saucer.fill"
    @State private var hydrationCoefficient: Double = 0.95
    
    private let availableIcons: [String] = [
        "cup.and.saucer.fill",
        "drop.fill",
        "leaf.fill",
        "wineglass.fill",
        "waterbottle.fill",
        "bubbles.and.sparkles.fill",
        "star.fill",
        "sparkles",
        "bolt.heart.fill",
        "heart.fill"
    ]
    
    public var body: some View {
        NavigationStack {
            Form {
                Section(header: Text(LocalizedStringKey("custom_drink_name_label"))) {
                    TextField(LocalizedStringKey("custom_drink_name_placeholder"), text: $name)
                        .autocorrectionDisabled()
                    
                    Picker(LocalizedStringKey("custom_drink_category_label"), selection: $selectedCategory) {
                        ForEach(DrinkCategory.allCases.filter { $0 != .custom }) { cat in
                            Text(cat.title).tag(cat)
                        }
                    }
                }
                
                Section(header: Text(LocalizedStringKey("custom_drink_icon_label"))) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(availableIcons, id: \.self) { icon in
                                Button {
                                    AppHaptics.tap()
                                    selectedIcon = icon
                                } label: {
                                    Image(systemName: icon)
                                        .font(.title2)
                                        .frame(width: 44, height: 44)
                                        .background(
                                            Circle()
                                                .fill(selectedIcon == icon ? AppTheme.paddyGreen : AppTheme.cardSurface)
                                        )
                                        .foregroundStyle(selectedIcon == icon ? .white : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Section(header: Text(LocalizedStringKey("custom_drink_coefficient_label"))) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(LocalizedStringKey("custom_drink_coefficient_label"))
                            Spacer()
                            Text(String(format: "%.2f (%.0f%%)", hydrationCoefficient, hydrationCoefficient * 100))
                                .font(.headline.weight(.bold))
                                .foregroundStyle(AppTheme.waterBlue)
                        }
                        
                        Slider(value: $hydrationCoefficient, in: 0.50...1.0, step: 0.05)
                            .tint(AppTheme.waterBlue)
                        
                        Text(LocalizedStringKey("custom_drink_coefficient_desc"))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(LocalizedStringKey("custom_drink_add_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(LocalizedStringKey("btn_save")) {
                        if !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            AppHaptics.tap()
                            viewModel.addCustomDrink(
                                name: name,
                                icon: selectedIcon,
                                category: selectedCategory.rawValue,
                                coefficient: hydrationCoefficient
                            )
                        }
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.paddyGreen)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
