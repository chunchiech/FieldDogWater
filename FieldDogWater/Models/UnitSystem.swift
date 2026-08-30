//
//  UnitSystem.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/25.
//

import Foundation

// MARK: - Volume Unit (ml / fl oz)

public enum VolumeUnit: String, CaseIterable, Identifiable, Codable {
    case ml = "ml"
    case flOz = "flOz"
    
    public var id: String { rawValue }
    
    public var symbol: String {
        switch self {
        case .ml: return "ml"
        case .flOz: return "fl oz"
        }
    }
    
    public var displayName: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .ml: return "Milliliters (ml)"
            case .flOz: return "Fluid Ounces (fl oz)"
            }
        }
        switch self {
        case .ml: return String(localized: "unit_ml_name", defaultValue: "Milliliters (ml)")
        case .flOz: return String(localized: "unit_floz_name", defaultValue: "Fluid Ounces (fl oz)")
        }
    }
    
    /// 1 US Fluid Ounce = 29.5735 Milliliters
    public static let mlToFlOzFactor: Double = 1.0 / 29.5735
    public static let flOzToMlFactor: Double = 29.5735
    
    /// Converts a storage amount in mL to this display unit
    public func fromML(_ ml: Double) -> Double {
        switch self {
        case .ml:
            return ml
        case .flOz:
            return ml * Self.mlToFlOzFactor
        }
    }
    
    /// Converts an amount in this unit to mL for storage
    public func toML(_ value: Double) -> Double {
        switch self {
        case .ml:
            return value
        case .flOz:
            return value * Self.flOzToMlFactor
        }
    }
    
    /// Formats an amount stored in mL into a display string with unit symbol
    public func format(ml: Double, includeUnit: Bool = true, fractionDigits: Int = 0) -> String {
        let value = fromML(ml)
        let numStr: String
        if self == .flOz && fractionDigits > 0 {
            numStr = String(format: "%.\(fractionDigits)f", value)
        } else {
            numStr = String(format: "%.0f", value.rounded())
        }
        if includeUnit {
            return "\(numStr) \(symbol)"
        }
        return numStr
    }
    
    /// Preset quick add buttons:
    /// Metric: +250 ml, +350 ml, +500 ml
    /// Imperial: +8 fl oz, +12 fl oz, +16 fl oz
    public var quickAddPresets: [(display: String, ml: Double, label: String)] {
        switch self {
        case .ml:
            return [
                ("+250", 250.0, "+250 ml"),
                ("+350", 350.0, "+350 ml"),
                ("+500", 500.0, "+500 ml")
            ]
        case .flOz:
            return [
                ("+8", 8.0 * Self.flOzToMlFactor, "+8 fl oz"),
                ("+12", 12.0 * Self.flOzToMlFactor, "+12 fl oz"),
                ("+16", 16.0 * Self.flOzToMlFactor, "+16 fl oz")
            ]
        }
    }
    
    /// Quick presets for custom sheet
    public var customSheetPresets: [Double] {
        switch self {
        case .ml:
            return [150, 200, 250, 300, 350, 400, 500, 750]
        case .flOz:
            return [5, 8, 10, 12, 16, 20, 24, 32]
        }
    }
    
    /// Default unit based on device locale
    public static var defaultUnit: VolumeUnit {
        let region = Locale.current.region?.identifier ?? ""
        if region.uppercased() == "US" {
            return .flOz
        }
        if (Locale.current as NSLocale).countryCode?.uppercased() == "US" {
            return .flOz
        }
        return .ml
    }
}

// MARK: - Weight Unit (kg / lbs)

public enum WeightUnit: String, CaseIterable, Identifiable, Codable {
    case kg = "kg"
    case lbs = "lbs"
    
    public var id: String { rawValue }
    
    public var symbol: String {
        switch self {
        case .kg: return "kg"
        case .lbs: return "lbs"
        }
    }
    
    public var displayName: String {
        switch self {
        case .kg: return "kg"
        case .lbs: return "lbs"
        }
    }
    
    /// 1 kg = 2.20462 lbs
    public static let kgToLbsFactor: Double = 2.20462
    public static let lbsToKgFactor: Double = 1.0 / 2.20462
    
    public func toKg(_ value: Double) -> Double {
        switch self {
        case .kg: return value
        case .lbs: return value * Self.lbsToKgFactor
        }
    }
    
    public func fromKg(_ kg: Double) -> Double {
        switch self {
        case .kg: return kg
        case .lbs: return kg * Self.kgToLbsFactor
        }
    }
    
    public func format(kg: Double) -> String {
        let val = fromKg(kg)
        return String(format: "%.0f %@", val.rounded(), symbol)
    }
    
    public static var defaultUnit: WeightUnit {
        let region = Locale.current.region?.identifier ?? ""
        if region.uppercased() == "US" {
            return .lbs
        }
        return .kg
    }
}

// MARK: - Biological Sex (Optional)

public enum BiologicalSex: String, CaseIterable, Identifiable, Codable {
    case unspecified = "unspecified"
    case male = "male"
    case female = "female"
    
    public var id: String { rawValue }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .male: return "Male"
            case .female: return "Female"
            case .unspecified: return "Prefer Not to Say"
            }
        }
        switch self {
        case .male: return String(localized: "sex_male", defaultValue: "Male")
        case .female: return String(localized: "sex_female", defaultValue: "Female")
        case .unspecified: return String(localized: "sex_unspecified", defaultValue: "Prefer Not to Say")
        }
    }
}
