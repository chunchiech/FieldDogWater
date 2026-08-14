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
        case .wasteland: return "荒地"
        case .tinySprouts: return "小草初萌"
        case .growingPlants: return "綠苗漸茂"
        case .ricePaddy: return "青青稻田"
        case .nearComplete: return "豐盈在望"
        case .lushParadise: return "豐收田野"
        }
    }
    
    public var description: String {
        switch self {
        case .wasteland: return "土地乾涸，期待甘霖滋潤……"
        case .tinySprouts: return "嫩芽破土而出，散發清新氣息！"
        case .growingPlants: return "綠草如茵，田野充滿生機！"
        case .ricePaddy: return "水波蕩漾，稻穗隨風搖擺！"
        case .nearComplete: return "陽光灑落，即將迎來大豐收！"
        case .lushParadise: return "田野豐盈，花草盛開，今天的大圓滿！"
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
}
