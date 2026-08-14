//
//  StreakManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation

public struct StreakManager {
    
    /// Calculate current streak and longest streak from historical day totals
    /// - Parameters:
    ///   - records: list of all water records
    ///   - dailyGoalML: target ml per day
    ///   - today: reference date
    /// - Returns: (currentStreak: Int, longestStreak: Int, completedDates: Set<Date>)
    public static func calculateStreak(
        records: [WaterRecord],
        dailyGoalML: Double,
        today: Date = Date(),
        calendar: Calendar = Calendar.current
    ) -> (currentStreak: Int, longestStreak: Int, completedDaysCount: Int) {
        guard !records.isEmpty && dailyGoalML > 0 else {
            return (0, 0, 0)
        }
        
        // Group records by calendar day (start of day)
        var dailyTotals: [Date: Double] = [:]
        for record in records {
            let day = calendar.startOfDay(for: record.timestamp)
            dailyTotals[day, default: 0.0] += record.hydrationAmountML
        }
        
        // Set of days that reached the goal
        let completedDays = Set(dailyTotals.filter { $0.value >= dailyGoalML }.map { $0.key })
        let totalCompletedCount = completedDays.count
        
        let startOfToday = calendar.startOfDay(for: today)
        guard let startOfYesterday = calendar.date(byAdding: .day, value: -1, to: startOfToday) else {
            return (completedDays.contains(startOfToday) ? 1 : 0, completedDays.contains(startOfToday) ? 1 : 0, totalCompletedCount)
        }
        
        // Calculate current streak
        var current = 0
        var checkDay: Date
        
        if completedDays.contains(startOfToday) {
            current = 1
            checkDay = startOfYesterday
        } else {
            // Today not yet reached; check if yesterday was completed
            checkDay = startOfYesterday
        }
        
        while completedDays.contains(checkDay) {
            current += 1
            guard let previousDay = calendar.date(byAdding: .day, value: -1, to: checkDay) else { break }
            checkDay = previousDay
        }
        
        // Calculate longest historical streak
        var longest = 0
        var tempStreak = 0
        let sortedDays = completedDays.sorted()
        
        if !sortedDays.isEmpty {
            tempStreak = 1
            longest = 1
            for i in 1..<sortedDays.count {
                let prev = sortedDays[i - 1]
                let curr = sortedDays[i]
                if let nextDay = calendar.date(byAdding: .day, value: 1, to: prev), calendar.isDate(nextDay, inSameDayAs: curr) {
                    tempStreak += 1
                } else {
                    tempStreak = 1
                }
                longest = max(longest, tempStreak)
            }
        }
        
        longest = max(longest, current)
        
        return (current, longest, totalCompletedCount)
    }
}
