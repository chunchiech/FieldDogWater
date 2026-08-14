//
//  HydrationCalculator.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation

public enum ActivityLevel: String, CaseIterable, Identifiable {
    case sedentary = "輕度活動 (久坐辦公)"
    case moderate = "中度活動 (日常通勤/輕運動)"
    case active = "高度活動 (規律運動/健身)"
    case veryActive = "高強度活動 (勞力密集/運動員)"
    
    public var id: String { rawValue }
    
    public var extraML: Double {
        switch self {
        case .sedentary: return 0.0
        case .moderate: return 350.0
        case .active: return 700.0
        case .veryActive: return 1100.0
        }
    }
}

public struct HydrationCalculator {
    public static let medicalDisclaimer = "本建議量僅供日常健康生活參考，並非醫療診斷或個別處方。如有腎臟疾病、心臟疾病或水腫等特殊身體狀況，請遵循專業醫師之指示。"
    
    /// Calculate general recommended daily hydration in mL
    /// - Parameters:
    ///   - weightKg: Body weight in kilograms (default 60 kg)
    ///   - activity: Activity level enum
    /// - Returns: Recommended intake in mL (rounded to nearest 50 ml)
    public static func estimateDailyGoal(weightKg: Double, activity: ActivityLevel) -> Double {
        let clampedWeight = max(30.0, min(180.0, weightKg))
        let base = clampedWeight * 33.0
        let total = base + activity.extraML
        // Round to nearest 50 mL
        let rounded = (total / 50.0).rounded() * 50.0
        return max(1200.0, min(4500.0, rounded))
    }
}
