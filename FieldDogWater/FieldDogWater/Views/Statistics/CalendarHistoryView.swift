//
//  CalendarHistoryView.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/23.
//

import SwiftUI

public struct CalendarHistoryView: View {
    @ObservedObject var viewModel: HydrationViewModel
    @ObservedObject var statsVM: StatisticsViewModel
    @ObservedObject var storeManager = StoreKitManager.shared
    
    @State private var selectedDayDate: Date? = nil
    
    public init(viewModel: HydrationViewModel, statsVM: StatisticsViewModel) {
        self.viewModel = viewModel
        self.statsVM = statsVM
    }
    
    public var body: some View {
        VStack(spacing: 16) {
            // MARK: - Month Navigator Header
            monthHeader
            
            // MARK: - Month Summary Cards (Completed Days, Total Intake, Streak)
            monthSummaryBar
            
            // MARK: - Weekdays Header
            weekdayHeader
            
            // MARK: - Days Grid Matrix
            calendarGrid
            
            // MARK: - Legend
            calendarLegend
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(AppTheme.cardSurface)
                .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
        )
        .sheet(item: Binding(
            get: { selectedDayDate.map { IdentifiableDate(date: $0) } },
            set: { selectedDayDate = $0?.date }
        )) { identDate in
            DayDetailView(date: identDate.date, viewModel: viewModel)
        }
    }
    
    // MARK: - Month Navigator Header
    
    private var monthHeader: some View {
        HStack {
            Button {
                AppHaptics.tap()
                statsVM.changeCalendarMonth(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.waterBlue)
                    .padding(8)
                    .background(Circle().fill(AppTheme.waterLight.opacity(0.6)))
            }
            .accessibilityIdentifier("calendar_prev_month_button")
            
            Spacer()
            
            Text(statsVM.formattedMonthTitle(statsVM.currentCalendarMonth))
                .font(.headline.weight(.black))
                .foregroundStyle(.primary)
            
            Spacer()
            
            Button {
                AppHaptics.tap()
                statsVM.changeCalendarMonth(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.waterBlue)
                    .padding(8)
                    .background(Circle().fill(AppTheme.waterLight.opacity(0.6)))
            }
            .accessibilityIdentifier("calendar_next_month_button")
        }
    }
    
    // MARK: - Month Summary Bar
    
    private var monthSummaryBar: some View {
        let completed = statsVM.monthCompletedDays(for: statsVM.currentCalendarMonth, records: viewModel.allRecords, dailyGoalML: viewModel.dailyGoalML)
        let totalIntake = statsVM.monthTotalIntakeML(for: statsVM.currentCalendarMonth, records: viewModel.allRecords)
        let streak = viewModel.currentStreak
        
        return HStack(spacing: 8) {
            summaryPill(
                icon: "checkmark.circle.fill",
                color: AppTheme.paddyGreen,
                title: LocalizedStringKey("calendar_summary_completed_days"),
                value: "\(completed)"
            )
            
            summaryPill(
                icon: "drop.fill",
                color: AppTheme.waterBlue,
                title: LocalizedStringKey("calendar_summary_total_intake"),
                value: String(format: "%.1fL", totalIntake / 1000.0)
            )
            
            summaryPill(
                icon: "flame.fill",
                color: Color.orange,
                title: LocalizedStringKey("stats_current_streak"),
                value: "\(streak)"
            )
        }
    }
    
    private func summaryPill(icon: String, color: Color, title: LocalizedStringKey, value: String) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
            
            Text(value)
                .font(.subheadline.weight(.black))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .padding(.horizontal, 4)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(uiColor: .systemGroupedBackground))
        )
    }
    
    // MARK: - Weekdays Header
    
    private var weekdayHeader: some View {
        let calendar = Calendar.current
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let firstWeekdayIndex = max(0, min(symbols.count, calendar.firstWeekday - 1))
        let orderedSymbols: [String] = {
            guard !symbols.isEmpty && firstWeekdayIndex < symbols.count else {
                return ["S", "M", "T", "W", "T", "F", "S"]
            }
            return Array(symbols[firstWeekdayIndex...] + symbols[..<firstWeekdayIndex])
        }()
        
        return HStack(spacing: 0) {
            ForEach(orderedSymbols.indices, id: \.self) { idx in
                Text(orderedSymbols[idx])
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    // MARK: - Calendar Grid Matrix
    
    private var calendarGrid: some View {
        let days = statsVM.calendarMatrix(
            for: statsVM.currentCalendarMonth,
            records: viewModel.allRecords,
            dailyGoalML: viewModel.dailyGoalML
        )
        
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 8) {
            ForEach(days) { day in
                calendarDayCell(day)
            }
        }
    }
    
    private func calendarDayCell(_ item: CalendarDayItem) -> some View {
        Button {
            if !item.isFuture {
                AppHaptics.tap()
                selectedDayDate = item.date
            }
        } label: {
            VStack(spacing: 2) {
                Text("\(item.dayNumber)")
                    .font(.system(size: 13, weight: item.isToday ? .black : (item.isCurrentMonth ? .semibold : .regular), design: .rounded))
                    .foregroundStyle(
                        item.isFuture ? Color(uiColor: .tertiaryLabel) :
                        (!item.isCurrentMonth ? Color(uiColor: .tertiaryLabel) : (item.isGoalReached ? .white : .primary))
                    )
                
                // Status icon or dot
                if item.isGoalReached && item.isCurrentMonth {
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .black))
                        .foregroundStyle(.white)
                } else if item.effectiveHydrationML > 0 && item.isCurrentMonth {
                    Circle()
                        .fill(AppTheme.waterBlue)
                        .frame(width: 5, height: 5)
                } else {
                    Spacer().frame(height: 5)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(
                cellBackground(for: item)
            )
            .overlay(
                cellBorder(for: item)
            )
        }
        .buttonStyle(.plain)
        .disabled(item.isFuture)
        .accessibilityIdentifier("calendar_day_\(item.dayNumber)_\(item.isCurrentMonth)")
    }
    
    @ViewBuilder
    private func cellBackground(for item: CalendarDayItem) -> some View {
        if item.isGoalReached && item.isCurrentMonth {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [AppTheme.freshSprout, AppTheme.paddyGreen],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: AppTheme.paddyGreen.opacity(0.3), radius: 3, y: 1)
        } else if item.effectiveHydrationML > 0 && item.isCurrentMonth {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AppTheme.waterLight.opacity(0.6))
        } else {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(uiColor: .systemGroupedBackground).opacity(item.isCurrentMonth ? 0.6 : 0.2))
        }
    }
    
    @ViewBuilder
    private func cellBorder(for item: CalendarDayItem) -> some View {
        if item.isToday {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(AppTheme.waterBlue, lineWidth: 2)
        } else {
            EmptyView()
        }
    }
    
    // MARK: - Calendar Legend
    
    private var calendarLegend: some View {
        HStack(spacing: 12) {
            HStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppTheme.paddyGreen)
                    .frame(width: 10, height: 10)
                Text(LocalizedStringKey("calendar_legend_achieved"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            HStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(AppTheme.waterLight)
                    .frame(width: 10, height: 10)
                Text(LocalizedStringKey("calendar_legend_drank"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            HStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(AppTheme.waterBlue, lineWidth: 1.5)
                    .frame(width: 10, height: 10)
                Text(LocalizedStringKey("tab_today"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 4)
    }
}

public struct IdentifiableDate: Identifiable {
    public var id: String { "\(date.timeIntervalSince1970)" }
    public let date: Date
}
