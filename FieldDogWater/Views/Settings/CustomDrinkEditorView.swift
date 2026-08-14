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
                Section(header: Text("飲品名稱與類別")) {
                    TextField("輸入飲品名稱（例如：阿里山金萱茶）", text: $name)
                    
                    Picker("所屬分類", selection: $selectedCategory) {
                        ForEach(DrinkCategory.allCases.filter { $0 != .custom }) { cat in
                            Text(cat.rawValue).tag(cat)
                        }
                    }
                }
                
                Section(header: Text("選擇圖示")) {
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
                
                Section(header: Text("補水係數估算")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("補水效率")
                            Spacer()
                            Text(String(format: "%.2f (%.0f%%)", hydrationCoefficient, hydrationCoefficient * 100))
                                .font(.headline.weight(.bold))
                                .foregroundStyle(AppTheme.waterBlue)
                        }
                        
                        Slider(value: $hydrationCoefficient, in: 0.50...1.0, step: 0.05)
                            .tint(AppTheme.waterBlue)
                        
                        Text("例如：每喝 100ml 此飲品，將計算為 \(Int(100 * hydrationCoefficient))ml 有效補水量。")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("新增自訂飲品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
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
