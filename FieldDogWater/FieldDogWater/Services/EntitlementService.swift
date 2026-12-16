//
//  EntitlementService.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/23.
//

import Foundation
import Combine
import SwiftUI

public protocol UserEntitlementProviding {
    var isPremium: Bool { get }
    func isDateRetroactive(_ date: Date, calendar: Calendar) -> Bool
    func canPerformRetroactiveLog(for date: Date, userProfile: UserProfile?, calendar: Calendar) -> Bool
    func remainingFreeRetroactiveLogs(for month: Date, userProfile: UserProfile?, calendar: Calendar) -> Int
    func recordRetroactiveLogUsed(on actionDate: Date, userProfile: UserProfile?)
}

@MainActor
public final class EntitlementService: ObservableObject, UserEntitlementProviding {
    public static let shared = EntitlementService()
    
    public static let maxFreeRetroactiveLogsPerMonth: Int = 1
    
    @Published private var overridePremiumState: Bool? = nil
    private var cancellables = Set<AnyCancellable>()
    
    public init() {
        StoreKitManager.shared.$isPremiumUnlocked
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                print("[StoreKit DEBUG] EntitlementService observed StoreKitManager $isPremiumUnlocked change.")
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
            
        NotificationCenter.default.publisher(for: .premiumEntitlementDidChange)
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    public var hasPremiumAccess: Bool {
        isPremium
    }
    
    public var isPremium: Bool {
        if let override = overridePremiumState {
            return override
        }
        return StoreKitManager.shared.isPremiumUnlocked
    }
    
    public func setDebugPremiumOverride(_ unlocked: Bool?) {
        self.overridePremiumState = unlocked
    }
    
    /// Checks whether a given timestamp is on a date strictly before today
    public func isDateRetroactive(_ date: Date, calendar: Calendar = .current) -> Bool {
        let startOfToday = calendar.startOfDay(for: Date())
        let startOfTarget = calendar.startOfDay(for: date)
        return startOfTarget < startOfToday
    }
    
    /// Calculates remaining free retroactive logs in the specified month
    public func remainingFreeRetroactiveLogs(for month: Date = Date(), userProfile: UserProfile?, calendar: Calendar = .current) -> Int {
        if isPremium {
            return Int.max
        }
        guard let profile = userProfile else {
            return Self.maxFreeRetroactiveLogsPerMonth
        }
        let usedCount = profile.retroactiveLogsCount(for: month, calendar: calendar)
        return max(0, Self.maxFreeRetroactiveLogsPerMonth - usedCount)
    }
    
    /// Determines if user can add a record for a specific date (today is always free & unlimited; past dates follow retroactive limits)
    public func canPerformRetroactiveLog(for date: Date, userProfile: UserProfile?, calendar: Calendar = .current) -> Bool {
        // Today or future dates (if allowed) are not retroactive logs
        if !isDateRetroactive(date, calendar: calendar) {
            return true
        }
        
        // PRO users have unlimited retroactive logging
        if isPremium {
            return true
        }
        
        // Free users have 1 retroactive log per calendar month
        let remaining = remainingFreeRetroactiveLogs(for: date, userProfile: userProfile, calendar: calendar)
        return remaining > 0
    }
    
    /// Records the usage of a retroactive log in the user's profile
    public func recordRetroactiveLogUsed(on actionDate: Date = Date(), userProfile: UserProfile?) {
        guard let profile = userProfile else { return }
        profile.retroactiveLogDates.append(actionDate)
    }
}
