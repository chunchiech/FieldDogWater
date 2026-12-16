//
//  DayDetailView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/23.
//

import SwiftUI

public struct DayDetailView: View {
    @State public var selectedDate: Date
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var editingRecord: WaterRecord? = nil
    @State private var showRetroactiveAddSheet: Bool = false
    
    public init(date: Date, viewModel: HydrationViewModel) {
        _selectedDate = State(initialValue: date)
        self.viewModel = viewModel
    }
    
    private var isToday: Bool {
        Calendar.current.isDateInToday(selectedDate)
    }
    
    private var isFuture: Bool {
        selectedDate > Calendar.current.startOfDay(for: Date())
    }
    
    private var dayRecords: [WaterRecord] {
        viewModel.records(for: selectedDate)
    }
    
    private var totalEffectiveML: Double {
        viewModel.effectiveHydration(for: selectedDate)
    }
    
    private var totalIntakeML: Double {
        viewModel.totalIntake(for: selectedDate)
    }
    
    private var dailyGoalML: Double {
        viewModel.dailyGoalML
    }
    
    private var progressRatio: Double {
        guard dailyGoalML > 0 else { return 0.0 }
        return totalEffectiveML / dailyGoalML
    }
    
    private var progressPercent: Int {
        Int((progressRatio * 100).rounded())
    }
    
    private var isGoalReached: Bool {
        totalEffectiveML >= dailyGoalML
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    // MARK: - Date Switcher Header
                    dateNavigationHeader
                    
                    // MARK: - Daily Goal & Hydration Summary Card
                    dailyProgressCard
                    
                    // MARK: - Actions (Add / Retroactive Log)
                    if !isFuture {
                        actionToolbar
                    }
                    
                    // MARK: - Water Records Section
                    recordsSection
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(dateTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(LocalizedStringKey("btn_done")) {
                        dismiss()
                    }
                    .accessibilityIdentifier("day_detail_done_button")
                }
            }
            .sheet(item: $editingRecord) { record in
                RecordEditSheet(record: record, viewModel: viewModel)
            }
            .sheet(isPresented: $showRetroactiveAddSheet) {
                RetroactiveAddSheet(targetDate: selectedDate, viewModel: viewModel)
            }
        }
    }
    
    private var dateTitle: String {
        if isToday {
            return String(localized: "tab_today")
        }
        return selectedDate.formatted(.dateTime.month().day())
    }
    
    // MARK: - Date Switcher Header
    
    private var dateNavigationHeader: some View {
        HStack {
            Button {
                AppHaptics.tap()
                if let prev = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate) {
                    selectedDate = prev
                }
            } label: {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.waterBlue)
            }
            .accessibilityIdentifier("day_prev_button")
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(selectedDate.formatted(.dateTime.year().month().day().weekday(.wide)))
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                
                if isToday {
                    Text(LocalizedStringKey("tab_today"))
                        .font(.caption2.weight(.bold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(AppTheme.waterLight))
                        .foregroundStyle(AppTheme.waterBlue)
                } else if isFuture {
                    Text(LocalizedStringKey("date_status_future"))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Button {
                AppHaptics.tap()
                if let next = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate) {
                    selectedDate = next
                }
            } label: {
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.waterBlue)
            }
            .accessibilityIdentifier("day_next_button")
        }
        .padding(.vertical, 4)
    }
    
    // MARK: - Daily Progress Card
    
    private var dailyProgressCard: some View {
        VStack(spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizedStringKey("day_detail_effective_hydration"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(viewModel.formatVolumeNumber(ml: totalEffectiveML))
                            .font(.system(size: 34, weight: .black, design: .rounded))
                            .foregroundStyle(isGoalReached ? AppTheme.paddyGreen : AppTheme.waterBlue)
                        
                        Text("/ \(viewModel.formatVolume(ml: dailyGoalML))")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Goal Achievement Badge
                VStack(alignment: .trailing, spacing: 4) {
                    if isGoalReached {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                            Text(LocalizedStringKey("status_goal_achieved"))
                        }
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(AppTheme.freshSprout.opacity(0.2)))
                        .foregroundStyle(AppTheme.paddyGreen)
                    } else {
                        Text("\(progressPercent)%")
                            .font(.title2.weight(.black))
                            .foregroundStyle(AppTheme.waterBlue)
                    }
                    
                    if totalIntakeML != totalEffectiveML {
                        Text(String.localizedStringWithFormat(String(localized: "day_detail_raw_total_format", defaultValue: "Actual Intake: %lld ml"), Int(totalIntakeML)))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            // Progress Bar
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(uiColor: .systemGray5))
                        .frame(height: 10)
                    
                    Capsule()
                        .fill(
                            isGoalReached ?
                            LinearGradient(colors: [AppTheme.freshSprout, AppTheme.paddyGreen], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [AppTheme.waterLight, AppTheme.waterBlue], startPoint: .leading, endPoint: .trailing)
                        )
                        .frame(width: max(0, min(proxy.size.width, proxy.size.width * CGFloat(progressRatio))), height: 10)
                }
            }
            .frame(height: 10)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
        )
    }
    
    // MARK: - Action Toolbar
    
    private var actionToolbar: some View {
        HStack(spacing: 12) {
            Button {
                AppHaptics.tap()
                showRetroactiveAddSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isToday ? "plus.circle.fill" : "calendar.badge.plus")
                        .font(.headline)
                    Text(isToday ? LocalizedStringKey("home_quick_add_title") : LocalizedStringKey("btn_retroactive_add"))
                        .font(.subheadline.weight(.bold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(AppTheme.waterBlue)
                )
                .foregroundStyle(.white)
                .shadow(color: AppTheme.waterBlue.opacity(0.3), radius: 6, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("day_detail_add_water_button")
        }
    }
    
    // MARK: - Records Section
    
    private var recordsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(LocalizedStringKey("day_detail_records_title"))
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                
                Spacer()
                
                Text(String.localizedStringWithFormat(String(localized: "day_detail_records_count_format", defaultValue: "%lld records total"), dayRecords.count))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            if dayRecords.isEmpty {
                VStack(spacing: 10) {
                    Image("DogHeroHappy")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 64, height: 64)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
                    
                    Text(LocalizedStringKey("day_detail_no_records"))
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 28)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(AppTheme.cardSurface)
                )
            } else {
                VStack(spacing: 10) {
                    ForEach(dayRecords) { record in
                        recordRow(record)
                    }
                }
            }
        }
    }
    
    private func recordRow(_ record: WaterRecord) -> some View {
        let drink = viewModel.drink(for: record)
        
        return Button {
            AppHaptics.tap()
            editingRecord = record
        } label: {
            HStack(spacing: 14) {
                // Beverage Icon
                Image(systemName: record.displayDrinkIcon)
                    .font(.title3)
                    .foregroundStyle(Color(hex: drink.colorHex))
                    .frame(width: 36, height: 36)
                    .background(
                        Circle()
                            .fill(Color(hex: drink.colorHex).opacity(0.12))
                    )
                
                // Drink info & note
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(record.displayDrinkName)
                            .font(.body.weight(.bold))
                            .foregroundStyle(.primary)
                        
                        Text(record.timestamp, format: .dateTime.hour().minute())
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    
                    if let note = record.note, !note.isEmpty {
                        Text(note)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    } else {
                        Text(String.localizedStringWithFormat(String(localized: "record_hydration_effective_format", defaultValue: "Effective Water: %lld ml"), Int(record.hydrationAmountML)))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                // Amount
                VStack(alignment: .trailing, spacing: 2) {
                    Text("+\(viewModel.formatVolume(ml: record.amountML))")
                        .font(.headline.weight(.black))
                        .foregroundStyle(AppTheme.waterBlue)
                    
                    Image(systemName: "pencil")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.cardSurface)
                    .shadow(color: Color.black.opacity(0.02), radius: 4, y: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("record_row_\(record.id)")
    }
}
