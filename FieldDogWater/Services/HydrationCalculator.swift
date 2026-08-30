//
//  HydrationCalculator.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation

public enum ActivityLevel: String, CaseIterable, Identifiable, Codable {
    case sedentary = "sedentary"
    case moderate = "moderate"
    case veryActive = "veryActive"
    
    public var id: String { rawValue }
    
    /// Hydration factor in ml per kg of body weight
    public var factorMLPerKg: Double {
        switch self {
        case .sedentary: return 30.0
        case .moderate: return 35.0
        case .veryActive: return 40.0
        }
    }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .sedentary: return "Sedentary"
            case .moderate: return "Moderately Active"
            case .veryActive: return "Highly Active"
            }
        }
        switch self {
        case .sedentary: return String(localized: "activity_sedentary", defaultValue: "Sedentary")
        case .moderate: return String(localized: "activity_moderate", defaultValue: "Moderately Active")
        case .veryActive: return String(localized: "activity_very_active", defaultValue: "Highly Active")
        }
    }
    
    public var subtitle: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .sedentary: return "Mostly sitting, with light movement"
            case .moderate: return "Frequently walking, occasional exercise"
            case .veryActive: return "Regular workouts, running, or outdoor work"
            }
        }
        switch self {
        case .sedentary: return String(localized: "activity_sedentary_desc", defaultValue: "Mostly sitting, with light movement")
        case .moderate: return String(localized: "activity_moderate_desc", defaultValue: "Frequently walking, occasional exercise")
        case .veryActive: return String(localized: "activity_very_active_desc", defaultValue: "Regular workouts, running, or outdoor work")
        }
    }
    
    public var badgeFactorText: String {
        "\(Int(factorMLPerKg)) ml/kg"
    }
}

public struct HydrationCalculator {
    public static let defaultDailyGoalML: Double = 2000.0
    public static let defaultWeightKg: Double = 60.0
    public static let defaultActivityLevel: ActivityLevel = .moderate
    
    public static var medicalDisclaimer: String {
        if LocaleHelper.isEnglish {
            return "This hydration goal estimate is calculated for general daily well-being only and does not constitute medical advice. Please consult your physician or healthcare provider for specific clinical, medical, or dietary requirements."
        }
        return String(localized: "calculator_disclaimer", defaultValue: "This hydration goal estimate is calculated for general daily well-being only and does not constitute medical advice. Please consult your physician or healthcare provider for specific clinical, medical, or dietary requirements.")
    }
    
    /// Calculate recommended daily hydration in mL: weightKg * activityFactor
    /// Biological sex is NOT used in the formula for version 1.0.
    public static func estimateDailyGoal(weightKg: Double, activity: ActivityLevel) -> Double {
        let clampedWeight = max(20.0, min(300.0, weightKg))
        let total = clampedWeight * activity.factorMLPerKg
        // Round to nearest 50 mL for neat, friendly goal
        let rounded = (total / 50.0).rounded() * 50.0
        return max(1000.0, min(5000.0, rounded))
    }
    
    /// Exact calculation without rounding
    public static func calculateExactGoal(weightKg: Double, activity: ActivityLevel) -> Double {
        let clampedWeight = max(20.0, min(300.0, weightKg))
        return clampedWeight * activity.factorMLPerKg
    }
}
