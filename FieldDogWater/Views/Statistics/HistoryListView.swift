//
//  HistoryListView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct HistoryListView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    
    @State private var editingRecord: WaterRecord? = nil
    
    public var body: some View {
        List {
            if viewModel.allRecords.isEmpty {
                VStack(spacing: 12) {
                    Image("DogHeroHappy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 90, height: 90)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .shadow(color: Color.black.opacity(0.08), radius: 4, y: 2)
                    
                    Text(LocalizedStringKey("history_empty"))
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                    Text(LocalizedStringKey("home_no_records_today"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .listRowBackground(Color.clear)
            } else {
                ForEach(groupedRecords.keys.sorted(by: >), id: \.self) { day in
                    Section(header: Text(formatSectionHeader(day))) {
                        let records = groupedRecords[day] ?? []
                        ForEach(records) { record in
                            let drink = DrinkCatalog.drink(for: record.drinkTypeID)
                            Button {
                                if storeManager.isPremiumUnlocked {
                                    editingRecord = record
                                } else {
                                    AppHaptics.warning()
                                    viewModel.showPaywallSheet = true
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: drink.icon)
                                        .font(.title3)
                                        .foregroundStyle(Color(hex: drink.colorHex))
                                        .frame(width: 28)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack {
                                            Text(drink.displayName)
                                                .font(.body.weight(.semibold))
                                                .foregroundStyle(.primary)
                                            
                                            if !storeManager.isPremiumUnlocked {
                                                Image(systemName: "lock.fill")
                                                    .font(.system(size: 10))
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                        
                                        if let note = record.note, !note.isEmpty {
                                            Text(note)
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    
                                    Spacer()
                                    
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("+\(Int(record.amountML)) \(String(localized: "unit_ml"))")
                                            .font(.body.weight(.bold))
                                            .foregroundStyle(AppTheme.waterBlue)
                                        
                                        Text(record.timestamp, format: .dateTime.hour().minute())
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { indexSet in
                            if storeManager.isPremiumUnlocked {
                                for index in indexSet {
                                    viewModel.deleteRecord(records[index])
                                }
                            } else {
                                AppHaptics.warning()
                                viewModel.showPaywallSheet = true
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(LocalizedStringKey("history_nav_title"))
        .sheet(item: $editingRecord) { record in
            RecordEditSheet(record: record, viewModel: viewModel)
        }
    }
    
    private var groupedRecords: [Date: [WaterRecord]] {
        let calendar = Calendar.current
        var dict: [Date: [WaterRecord]] = [:]
        for r in viewModel.allRecords {
            let day = calendar.startOfDay(for: r.timestamp)
            dict[day, default: []].append(r)
        }
        return dict
    }
    
    private func formatSectionHeader(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return String(localized: "tab_today")
        } else {
            return date.formatted(.dateTime.month().day().weekday(.wide))
        }
    }
}
