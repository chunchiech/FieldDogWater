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
        switch self {
        case .wasteland: return String(localized: "field_stage_wasteland")
        case .tinySprouts: return String(localized: "field_stage_tiny_sprouts")
        case .growingPlants: return String(localized: "field_stage_growing_plants")
        case .ricePaddy: return String(localized: "field_stage_rice_paddy")
        case .nearComplete: return String(localized: "field_stage_near_complete")
        case .lushParadise: return String(localized: "field_stage_lush_paradise")
        }
    }
    
    public var description: String {
        switch self {
        case .wasteland: return String(localized: "field_stage_wasteland")
        case .tinySprouts: return String(localized: "field_stage_tiny_sprouts")
        case .growingPlants: return String(localized: "field_stage_growing_plants")
        case .ricePaddy: return String(localized: "field_stage_rice_paddy")
        case .nearComplete: return String(localized: "field_stage_near_complete")
        case .lushParadise: return String(localized: "field_stage_lush_paradise")
        }
    }
}

public enum FieldTheme: String, Codable, CaseIterable {
    case paddy = "稻田"
    case wheat = "麥浪"
    case tea = "茶園"
    case river = "溪畔"
    case flower = "花海"
    case bamboo = "竹林"
    case orchard = "果園"
    case terrace = "梯田"
}

public struct FieldScene: Identifiable, Hashable, Codable {
    public let id: String
    public let name: String
    public let englishName: String
    public let description: String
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
        self.theme = theme
        self.skyColorHex = skyColorHex
        self.groundColorHex = groundColorHex
        self.premiumRequired = premiumRequired
        self.unlockedByDefault = unlockedByDefault
    }
    
    public var displayName: String {
        let key = "field_name_\(id)"
        let fallback = Locale.current.language.languageCode?.identifier == "en" ? englishName : name
        return NSLocalizedString(key, value: fallback, comment: "")
    }
    
    public var displayDescription: String {
        let key = "field_desc_\(id)"
        return NSLocalizedString(key, value: description, comment: "")
    }
}
