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
    case sevenDays = "週 (7天)"
    case thirtyDays = "月 (30天)"
    case lifetime = "全部"
    
    public var id: String { rawValue }
    
    public var title: String {
        switch self {
        case .sevenDays: return String(localized: "stats_range_week", defaultValue: "週 (7天)")
        case .thirtyDays: return String(localized: "stats_range_month", defaultValue: "月 (30天)")
        case .lifetime: return String(localized: "stats_range_lifetime", defaultValue: "全部")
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
            let drink = DrinkCatalog.drink(for: record.drinkTypeID)
            let catName = drink.category.title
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
}
