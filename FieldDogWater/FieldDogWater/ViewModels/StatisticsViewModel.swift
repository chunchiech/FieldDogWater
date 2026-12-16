//
//  StatisticsViewModel.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI
import Charts
import Combine

public enum StatsTimeRange: String, CaseIterable, Identifiable {
    case sevenDays = "7days"
    case thirtyDays = "30days"
    case lifetime = "lifetime"
    
    public var id: String { rawValue }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .sevenDays: return "Week (7 Days)"
            case .thirtyDays: return "Month (30 Days)"
            case .lifetime: return "All Time"
            }
        }
        switch self {
        case .sevenDays: return String(localized: "stats_range_week", defaultValue: "Week (7 Days)")
        case .thirtyDays: return String(localized: "stats_range_month", defaultValue: "Month (30 Days)")
        case .lifetime: return String(localized: "stats_range_lifetime", defaultValue: "All Time")
        }
    }
    
    public var premiumRequired: Bool {
        switch self {
        case .sevenDays: return false
        case .thirtyDays, .lifetime: return true
        }
    }
}

public struct DailyHydrationChartItem: Identifiable {
    public var id: String { dateFormatted }
    public let date: Date
    public let dateFormatted: String
    public let effectiveML: Double
    public let goalML: Double
    public let isGoalReached: Bool
}

public struct DrinkDistributionItem: Identifiable {
    public var id: String { categoryName }
    public let categoryName: String
    public let totalML: Double
    public let percentage: Double
    public let color: Color
}

@MainActor
public final class StatisticsViewModel: ObservableObject {
    @Published public var selectedRange: StatsTimeRange = .sevenDays
    
    public init() {}
    
    public func chartData(records: [WaterRecord], dailyGoalML: Double, range: StatsTimeRange) -> [DailyHydrationChartItem] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var daysToInclude: [Date] = []
        let count: Int
        
        switch range {
        case .sevenDays:
            count = 7
        case .thirtyDays:
            count = 30
        case .lifetime:
            if let earliest = records.map(\.timestamp).min() {
                let earliestDay = calendar.startOfDay(for: earliest)
                let components = calendar.dateComponents([.day], from: earliestDay, to: today)
                count = max(7, min(180, (components.day ?? 0) + 1))
            } else {
                count = 7
            }
        }
        
        for i in (0..<count).reversed() {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                daysToInclude.append(date)
            }
        }
        
        // Group records by start of day
        var map: [Date: Double] = [:]
        for r in records {
            let d = calendar.startOfDay(for: r.timestamp)
            map[d, default: 0.0] += r.hydrationAmountML
        }
        
        return daysToInclude.map { day in
            let amount = map[day] ?? 0.0
            let formattedStr = day.formatted(.dateTime.month().day())
            return DailyHydrationChartItem(
                date: day,
                dateFormatted: formattedStr,
                effectiveML: amount,
                goalML: dailyGoalML,
                isGoalReached: amount >= dailyGoalML
            )
        }
    }
    
    public func drinkDistribution(records: [WaterRecord], range: StatsTimeRange) -> [DrinkDistributionItem] {
        let filtered = filterRecords(records: records, range: range)
        guard !filtered.isEmpty else { return [] }
        
        var categoryTotals: [String: Double] = [:]
        var grandTotal: Double = 0.0
        
        for record in filtered {
            let catName: String
            if let found = DrinkCatalog.allDrinks.first(where: { $0.id == record.drinkTypeID }) {
                catName = found.category.title
            } else if record.drinkName != nil {
                catName = DrinkCategory.custom.title
            } else {
                catName = DrinkCatalog.drink(for: record.drinkTypeID).category.title
            }
            categoryTotals[catName, default: 0.0] += record.amountML
            grandTotal += record.amountML
        }
        
        guard grandTotal > 0 else { return [] }
        
        let colors: [Color] = [
            AppTheme.waterBlue,
            AppTheme.paddyGreen,
            AppTheme.dogYellow,
            AppTheme.terracotta,
            AppTheme.streamCyan,
            Color.purple,
            Color.orange,
            Color.pink
        ]
        
        var items: [DrinkDistributionItem] = []
        var colorIdx = 0
        
        for (cat, total) in categoryTotals.sorted(by: { $0.value > $1.value }) {
            let pct = (total / grandTotal) * 100.0
            items.append(DrinkDistributionItem(
                categoryName: cat,
                totalML: total,
                percentage: pct,
                color: colors[colorIdx % colors.count]
            ))
            colorIdx += 1
        }
        
        return items
    }
    
    public func filterRecords(records: [WaterRecord], range: StatsTimeRange) -> [WaterRecord] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        switch range {
        case .sevenDays:
            guard let start = calendar.date(byAdding: .day, value: -6, to: today) else { return records }
            return records.filter { $0.timestamp >= start }
        case .thirtyDays:
            guard let start = calendar.date(byAdding: .day, value: -29, to: today) else { return records }
            return records.filter { $0.timestamp >= start }
        case .lifetime:
            return records
        }
    }
    
    public func averageDailyIntake(records: [WaterRecord], range: StatsTimeRange) -> Double {
        let items = chartData(records: records, dailyGoalML: 2000, range: range)
        guard !items.isEmpty else { return 0.0 }
        let total = items.reduce(0.0) { $0 + $1.effectiveML }
        return total / Double(items.count)
    }
    
    public func goalCompletionRate(records: [WaterRecord], dailyGoalML: Double, range: StatsTimeRange) -> Double {
        let items = chartData(records: records, dailyGoalML: dailyGoalML, range: range)
        guard !items.isEmpty else { return 0.0 }
        let completed = items.filter { $0.isGoalReached }.count
        return (Double(completed) / Double(items.count)) * 100.0
    }
    
    public func completedDaysCount(records: [WaterRecord], dailyGoalML: Double, range: StatsTimeRange) -> Int {
        let items = chartData(records: records, dailyGoalML: dailyGoalML, range: range)
        return items.filter { $0.isGoalReached }.count
    }
    
    public func totalDaysCount(range: StatsTimeRange) -> Int {
        switch range {
        case .sevenDays: return 7
        case .thirtyDays: return 30
        case .lifetime: return 30
        }
    }
    
    public func highestDailyIntake(records: [WaterRecord], range: StatsTimeRange) -> Double {
        let items = chartData(records: records, dailyGoalML: 2000, range: range)
        return items.map(\.effectiveML).max() ?? 0.0
    }
    
    public func fieldGrowthContribution(records: [WaterRecord], dailyGoalML: Double, range: StatsTimeRange) -> Int {
        let reached = completedDaysCount(records: records, dailyGoalML: dailyGoalML, range: range)
        // Each completed day contributes approx +3.5% to the active field scenery
        return min(100, reached * 4)
    }
    
    public func calculatedStreak(records: [WaterRecord], dailyGoalML: Double) -> (current: Int, longest: Int) {
        guard !records.isEmpty else { return (0, 0) }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        var dailyTotals: [Date: Double] = [:]
        for r in records {
            let d = calendar.startOfDay(for: r.timestamp)
            dailyTotals[d, default: 0.0] += r.hydrationAmountML
        }
        
        // Calculate current streak backwards from today or yesterday
        var current = 0
        var checkDate = today
        
        let todayAmount = dailyTotals[today] ?? 0.0
        if todayAmount >= dailyGoalML {
            current += 1
            if let yesterday = calendar.date(byAdding: .day, value: -1, to: checkDate) {
                checkDate = yesterday
            }
        } else {
            // Check if streak was active up to yesterday
            if let yesterday = calendar.date(byAdding: .day, value: -1, to: today) {
                checkDate = yesterday
            }
        }
        
        while let amount = dailyTotals[checkDate], amount >= dailyGoalML {
            current += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = prev
        }
        
        // Calculate longest streak across all recorded days
        let sortedDays = dailyTotals.keys.sorted()
        var longest = 0
        var runningStreak = 0
        var previousDay: Date? = nil
        
        for day in sortedDays {
            let amount = dailyTotals[day] ?? 0.0
            if amount >= dailyGoalML {
                if let prev = previousDay, let diff = calendar.dateComponents([.day], from: prev, to: day).day, diff == 1 {
                    runningStreak += 1
                } else {
                    runningStreak = 1
                }
                longest = max(longest, runningStreak)
            } else {
                runningStreak = 0
            }
            previousDay = day
        }
        
        return (current, max(current, longest))
    }
    
    // MARK: - Calendar History Calculation & Matrix
    
    @Published public var currentCalendarMonth: Date = Calendar.current.startOfDay(for: Date())
    
    public func changeCalendarMonth(by months: Int) {
        if let newMonth = Calendar.current.date(byAdding: .month, value: months, to: currentCalendarMonth) {
            currentCalendarMonth = newMonth
        }
    }
    
    public func formattedMonthTitle(_ date: Date = Date(), calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale.current
        formatter.dateFormat = DateFormatter.dateFormat(fromTemplate: "yyyyMMMM", options: 0, locale: Locale.current)
        return formatter.string(from: date)
    }
    
    public func calendarMatrix(
        for month: Date,
        records: [WaterRecord],
        dailyGoalML: Double,
        calendar: Calendar = .current
    ) -> [CalendarDayItem] {
        let components = calendar.dateComponents([.year, .month], from: month)
        guard let startOfMonth = calendar.date(from: components),
              let monthRange = calendar.range(of: .day, in: .month, for: startOfMonth) else {
            return []
        }
        
        let startOfToday = calendar.startOfDay(for: Date())
        
        // Group all records by start of day
        var dailyTotals: [Date: Double] = [:]
        var dailyCounts: [Date: Int] = [:]
        for r in records {
            let day = calendar.startOfDay(for: r.timestamp)
            dailyTotals[day, default: 0.0] += r.hydrationAmountML
            dailyCounts[day, default: 0] += 1
        }
        
        var items: [CalendarDayItem] = []
        
        // 1. Calculate leading padding days from previous month
        let firstDayWeekday = calendar.component(.weekday, from: startOfMonth)
        let firstWeekdayIndex = calendar.firstWeekday // 1 = Sunday, 2 = Monday
        let leadingPadding = (firstDayWeekday - firstWeekdayIndex + 7) % 7
        
        if leadingPadding > 0 {
            for offset in (1...leadingPadding).reversed() {
                if let prevDate = calendar.date(byAdding: .day, value: -offset, to: startOfMonth) {
                    let day = calendar.startOfDay(for: prevDate)
                    let amount = dailyTotals[day] ?? 0.0
                    let count = dailyCounts[day] ?? 0
                    let isToday = calendar.isDate(day, inSameDayAs: startOfToday)
                    let isFuture = day > startOfToday
                    
                    items.append(CalendarDayItem(
                        date: day,
                        dayNumber: calendar.component(.day, from: day),
                        isCurrentMonth: false,
                        isToday: isToday,
                        isFuture: isFuture,
                        effectiveHydrationML: amount,
                        goalML: dailyGoalML,
                        isGoalReached: amount >= dailyGoalML,
                        recordCount: count
                    ))
                }
            }
        }
        
        // 2. Add current month's days
        for dayOffset in 0..<monthRange.count {
            if let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfMonth) {
                let day = calendar.startOfDay(for: date)
                let amount = dailyTotals[day] ?? 0.0
                let count = dailyCounts[day] ?? 0
                let isToday = calendar.isDate(day, inSameDayAs: startOfToday)
                let isFuture = day > startOfToday
                
                items.append(CalendarDayItem(
                    date: day,
                    dayNumber: dayOffset + 1,
                    isCurrentMonth: true,
                    isToday: isToday,
                    isFuture: isFuture,
                    effectiveHydrationML: amount,
                    goalML: dailyGoalML,
                    isGoalReached: amount >= dailyGoalML,
                    recordCount: count
                ))
            }
        }
        
        // 3. Add trailing padding days from next month to round out the grid to full weeks (multiples of 7)
        let remaining = (7 - (items.count % 7)) % 7
        if remaining > 0, let lastDay = items.last?.date {
            for offset in 1...remaining {
                if let nextDate = calendar.date(byAdding: .day, value: offset, to: lastDay) {
                    let day = calendar.startOfDay(for: nextDate)
                    let amount = dailyTotals[day] ?? 0.0
                    let count = dailyCounts[day] ?? 0
                    let isToday = calendar.isDate(day, inSameDayAs: startOfToday)
                    let isFuture = day > startOfToday
                    
                    items.append(CalendarDayItem(
                        date: day,
                        dayNumber: calendar.component(.day, from: day),
                        isCurrentMonth: false,
                        isToday: isToday,
                        isFuture: isFuture,
                        effectiveHydrationML: amount,
                        goalML: dailyGoalML,
                        isGoalReached: amount >= dailyGoalML,
                        recordCount: count
                    ))
                }
            }
        }
        
        return items
    }
    
    public func monthCompletedDays(
        for month: Date,
        records: [WaterRecord],
        dailyGoalML: Double,
        calendar: Calendar = .current
    ) -> Int {
        let items = calendarMatrix(for: month, records: records, dailyGoalML: dailyGoalML, calendar: calendar)
        return items.filter { $0.isCurrentMonth && $0.isGoalReached }.count
    }
    
    public func monthTotalIntakeML(
        for month: Date,
        records: [WaterRecord],
        calendar: Calendar = .current
    ) -> Double {
        let calendar = Calendar.current
        return records.filter {
            calendar.isDate($0.timestamp, equalTo: month, toGranularity: .month)
        }.reduce(0.0) { $0 + $1.hydrationAmountML }
    }
    
    public func streakContribution(
        records: [WaterRecord],
        dailyGoalML: Double
    ) -> Int {
        let result = StreakManager.calculateStreak(records: records, dailyGoalML: dailyGoalML)
        return result.currentStreak
    }
    
    public func dayDetailSummary(
        for date: Date,
        records: [WaterRecord],
        dailyGoalML: Double,
        calendar: Calendar = .current
    ) -> DayDetailSummary {
        let dayRecords = records.filter { calendar.isDate($0.timestamp, inSameDayAs: date) }
            .sorted(by: { $0.timestamp > $1.timestamp })
        
        let totalIntake = dayRecords.reduce(0.0) { $0 + $1.amountML }
        let effectiveHydration = dayRecords.reduce(0.0) { $0 + $1.hydrationAmountML }
        let isGoalReached = dailyGoalML > 0 && effectiveHydration >= dailyGoalML
        let isToday = calendar.isDateInToday(date)
        let isFuture = date > calendar.startOfDay(for: Date())
        
        return DayDetailSummary(
            date: date,
            totalIntakeML: totalIntake,
            effectiveHydrationML: effectiveHydration,
            dailyGoalML: dailyGoalML,
            isGoalReached: isGoalReached,
            isToday: isToday,
            isFuture: isFuture,
            records: dayRecords
        )
    }
}

public struct CalendarDayItem: Identifiable {
    public var id: String { "\(date.timeIntervalSince1970)_\(isCurrentMonth)" }
    public let date: Date
    public let dayNumber: Int
    public let isCurrentMonth: Bool
    public let isToday: Bool
    public let isFuture: Bool
    public let effectiveHydrationML: Double
    public let goalML: Double
    public let isGoalReached: Bool
    public let recordCount: Int
    
    public var progressRatio: Double {
        guard goalML > 0 else { return 0.0 }
        return min(1.0, effectiveHydrationML / goalML)
    }
}

public struct DayDetailSummary {
    public let date: Date
    public let totalIntakeML: Double
    public let effectiveHydrationML: Double
    public let dailyGoalML: Double
    public let isGoalReached: Bool
    public let isToday: Bool
    public let isFuture: Bool
    public let records: [WaterRecord]
    
    public var progressPercentage: Int {
        guard dailyGoalML > 0 else { return 0 }
        return Int(((effectiveHydrationML / dailyGoalML) * 100).rounded())
    }
}
