//
//  Field.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum FieldStage: CaseIterable {
    case wasteland    // 0 - 20%: 荒地
    case tinySprouts  // 20 - 40%: 小草
    case growingPlants// 40 - 60%: 植物增加
    case ricePaddy    // 60 - 80%: 稻田
    case nearComplete // 80 - 99%: 完整度提高
    case lushParadise // 100%+: 完整田野
    
    public static func from(progress: Double) -> FieldStage {
        switch progress {
        case ..<0.20: return .wasteland
        case 0.20..<0.40: return .tinySprouts
        case 0.40..<0.60: return .growingPlants
        case 0.60..<0.80: return .ricePaddy
        case 0.80..<1.0: return .nearComplete
        default: return .lushParadise
        }
    }
    
    public var stageName: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .wasteland: return "Barren Field"
            case .tinySprouts: return "Tiny Sprouts"
            case .growingPlants: return "Growing Plants"
            case .ricePaddy: return "Rice Paddy"
            case .nearComplete: return "Ripening Field"
            case .lushParadise: return "Lush Paradise"
            }
        }
        switch self {
        case .wasteland: return String(localized: "field_stage_wasteland", defaultValue: "Barren Field")
        case .tinySprouts: return String(localized: "field_stage_tiny_sprouts", defaultValue: "Tiny Sprouts")
        case .growingPlants: return String(localized: "field_stage_growing_plants", defaultValue: "Growing Plants")
        case .ricePaddy: return String(localized: "field_stage_rice_paddy", defaultValue: "Rice Paddy")
        case .nearComplete: return String(localized: "field_stage_near_complete", defaultValue: "Ripening Field")
        case .lushParadise: return String(localized: "field_stage_lush_paradise", defaultValue: "Lush Paradise")
        }
    }
    
    public var description: String {
        stageName
    }
}

public enum FieldTheme: String, Codable, CaseIterable {
    case paddy = "paddy"
    case wheat = "wheat"
    case tea = "tea"
    case river = "river"
    case flower = "flower"
    case bamboo = "bamboo"
    case orchard = "orchard"
    case terrace = "terrace"
    
    public var title: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .paddy: return "Paddy"
            case .wheat: return "Wheat"
            case .tea: return "Tea Garden"
            case .river: return "Riverside"
            case .flower: return "Flower Sea"
            case .bamboo: return "Bamboo"
            case .orchard: return "Orchard"
            case .terrace: return "Terraces"
            }
        }
        switch self {
        case .paddy: return String(localized: "field_theme_paddy", defaultValue: "Paddy")
        case .wheat: return String(localized: "field_theme_wheat", defaultValue: "Wheat")
        case .tea: return String(localized: "field_theme_tea", defaultValue: "Tea Garden")
        case .river: return String(localized: "field_theme_river", defaultValue: "Riverside")
        case .flower: return String(localized: "field_theme_flower", defaultValue: "Flower Sea")
        case .bamboo: return String(localized: "field_theme_bamboo", defaultValue: "Bamboo")
        case .orchard: return String(localized: "field_theme_orchard", defaultValue: "Orchard")
        case .terrace: return String(localized: "field_theme_terrace", defaultValue: "Terraces")
        }
    }
}

public struct FieldScene: Identifiable, Hashable, Codable {
    public let id: String
    public let name: String
    public let englishName: String
    public let description: String
    public let englishDescription: String
    public let theme: FieldTheme
    public let skyColorHex: String
    public let groundColorHex: String
    public let premiumRequired: Bool
    public let unlockedByDefault: Bool
    
    public init(
        id: String,
        name: String,
        englishName: String,
        description: String,
        englishDescription: String = "",
        theme: FieldTheme = .paddy,
        skyColorHex: String = "81D4FA",
        groundColorHex: String = "4CAF50",
        premiumRequired: Bool = false,
        unlockedByDefault: Bool = false
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.description = description
        self.englishDescription = englishDescription
        self.theme = theme
        self.skyColorHex = skyColorHex
        self.groundColorHex = groundColorHex
        self.premiumRequired = premiumRequired
        self.unlockedByDefault = unlockedByDefault
    }
    
    public var displayName: String {
        if LocaleHelper.isEnglish {
            return englishName.isEmpty ? name : englishName
        }
        let key = "field_name_\(id)"
        return NSLocalizedString(key, value: name, comment: "")
    }
    
    public var displayDescription: String {
        if LocaleHelper.isEnglish {
            return englishDescription.isEmpty ? description : englishDescription
        }
        let key = "field_desc_\(id)"
        return NSLocalizedString(key, value: description, comment: "")
    }
}
