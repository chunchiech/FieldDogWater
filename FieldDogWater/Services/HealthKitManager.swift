//
//  HealthKitManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import HealthKit
import SwiftUI
import Combine

public enum HealthKitStatus {
    case unavailable
    case notDetermined
    case authorized
    case denied
}

@MainActor
public final class HealthKitManager: ObservableObject {
    public static let shared = HealthKitManager()
    
    private let healthStore: HKHealthStore?
    
    @Published public private(set) var status: HealthKitStatus = .notDetermined
    @Published public private(set) var isAvailable: Bool = false
    
    private let waterQuantityType = HKQuantityType.quantityType(forIdentifier: .dietaryWater)
    
    public init() {
        if HKHealthStore.isHealthDataAvailable() {
            self.healthStore = HKHealthStore()
            self.isAvailable = true
            checkAuthorizationStatus()
        } else {
            self.healthStore = nil
            self.isAvailable = false
            self.status = .unavailable
        }
    }
    
    public func checkAuthorizationStatus() {
        guard let healthStore = healthStore, let waterType = waterQuantityType else {
            self.status = .unavailable
            return
        }
        
        let authStatus = healthStore.authorizationStatus(for: waterType)
        switch authStatus {
        case .notDetermined:
            self.status = .notDetermined
        case .sharingAuthorized:
            self.status = .authorized
        case .sharingDenied:
            self.status = .denied
        @unknown default:
            self.status = .notDetermined
        }
    }
    
    public func requestAuthorization() async -> Bool {
        guard let healthStore = healthStore, let waterType = waterQuantityType else {
            self.status = .unavailable
            return false
        }
        
        let typesToShare: Set<HKSampleType> = [waterType]
        let typesToRead: Set<HKObjectType> = [waterType]
        
        do {
            try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)
            checkAuthorizationStatus()
            return status == .authorized
        } catch {
            print("HealthKit authorization failed: \(error.localizedDescription)")
            checkAuthorizationStatus()
            return false
        }
    }
    
    /// Save water intake to Apple Health
    public func saveWater(amountML: Double, date: Date = Date()) async -> Bool {
        guard let healthStore = healthStore,
              let waterType = waterQuantityType,
              status == .authorized else {
            return false
        }
        
        let unit = HKUnit.literUnit(with: .milli)
        let quantity = HKQuantity(unit: unit, doubleValue: amountML)
        let sample = HKQuantitySample(type: waterType, quantity: quantity, start: date, end: date)
        
        do {
            try await healthStore.save(sample)
            return true
        } catch {
            print("Failed to save water intake to HealthKit: \(error.localizedDescription)")
            return false
        }
    }
    
    /// Read today's dietary water intake from HealthKit
    public func fetchTodayWaterIntake() async -> Double {
        guard let healthStore = healthStore,
              let waterType = waterQuantityType,
              status == .authorized else {
            return 0.0
        }
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) ?? Date()
        
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: endOfDay, options: .strictStartDate)
        
        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: waterType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, result, error in
                guard let sum = result?.sumQuantity() else {
                    continuation.resume(returning: 0.0)
                    return
                }
                let ml = sum.doubleValue(for: HKUnit.literUnit(with: .milli))
                continuation.resume(returning: ml)
            }
            healthStore.execute(query)
        }
    }
}
