//
//  Dog.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum DogRarity: String, CaseIterable, Codable {
    case common = "普通"
    case rare = "稀有"
    case epic = "史詩"
    case legendary = "傳奇"
    
    public var title: String {
        switch self {
        case .common: return String(localized: "dog_rarity_common")
        case .rare: return String(localized: "dog_rarity_rare")
        case .epic: return String(localized: "dog_rarity_epic")
        case .legendary: return String(localized: "dog_rarity_legendary")
        }
    }
    
    public var badgeColor: Color {
        switch self {
        case .common: return Color.gray
        case .rare: return Color.blue
        case .epic: return Color.purple
        case .legendary: return Color.orange
        }
    }
    
    public var icon: String {
        switch self {
        case .common: return "circle.fill"
        case .rare: return "sparkle"
        case .epic: return "star.fill"
        case .legendary: return "crown.fill"
        }
    }
}

public enum DogCoatColor: String, Codable, CaseIterable {
    case yellow = "黃毛"
    case black = "黑毛"
    case white = "白毛"
    case spotted = "花斑"
    case yellowWhite = "黃白相間"
    case blackBack = "黑背黃身"
    case redBrown = "赤褐"
    case grayWolf = "灰狼色"
    case cream = "奶油色"
    case tigerStripe = "虎斑"
    
    public var title: String {
        switch self {
        case .yellow: return String(localized: "coat_color_yellow", defaultValue: "黃毛")
        case .black: return String(localized: "coat_color_black", defaultValue: "黑毛")
        case .white: return String(localized: "coat_color_white", defaultValue: "白毛")
        case .spotted: return String(localized: "coat_color_spotted", defaultValue: "花斑")
        case .yellowWhite: return String(localized: "coat_color_yellow_white", defaultValue: "黃白相間")
        case .blackBack: return String(localized: "coat_color_black_back", defaultValue: "黑背黃身")
        case .redBrown: return String(localized: "coat_color_red_brown", defaultValue: "赤褐")
        case .grayWolf: return String(localized: "coat_color_gray_wolf", defaultValue: "灰狼色")
        case .cream: return String(localized: "coat_color_cream", defaultValue: "奶油色")
        case .tigerStripe: return String(localized: "coat_color_tiger_stripe", defaultValue: "虎斑")
        }
    }
    
    public var primaryColor: Color {
        switch self {
        case .yellow: return Color(red: 0.90, green: 0.65, blue: 0.30)
        case .black: return Color(red: 0.20, green: 0.20, blue: 0.22)
        case .white: return Color(red: 0.96, green: 0.95, blue: 0.92)
        case .spotted: return Color(red: 0.92, green: 0.88, blue: 0.80)
        case .yellowWhite: return Color(red: 0.90, green: 0.65, blue: 0.30)
        case .blackBack: return Color(red: 0.85, green: 0.58, blue: 0.26)
        case .redBrown: return Color(red: 0.78, green: 0.40, blue: 0.22)
        case .grayWolf: return Color(red: 0.55, green: 0.55, blue: 0.58)
        case .cream: return Color(red: 0.98, green: 0.92, blue: 0.80)
        case .tigerStripe: return Color(red: 0.80, green: 0.55, blue: 0.25)
        }
    }
    
    public var secondaryColor: Color {
        switch self {
        case .yellow: return Color(red: 0.96, green: 0.82, blue: 0.55)
        case .black: return Color(red: 0.35, green: 0.35, blue: 0.38)
        case .white: return Color(red: 0.90, green: 0.88, blue: 0.85)
        case .spotted: return Color(red: 0.25, green: 0.25, blue: 0.28)
        case .yellowWhite: return Color(red: 0.98, green: 0.96, blue: 0.92)
        case .blackBack: return Color(red: 0.18, green: 0.18, blue: 0.20)
        case .redBrown: return Color(red: 0.90, green: 0.60, blue: 0.40)
        case .grayWolf: return Color(red: 0.30, green: 0.30, blue: 0.32)
        case .cream: return Color(red: 1.0, green: 0.98, blue: 0.94)
        case .tigerStripe: return Color(red: 0.25, green: 0.20, blue: 0.15)
        }
    }
}

public enum DogEarType: String, Codable, CaseIterable {
    case prick = "直立耳"
    case floppy = "垂耳"
    case semiPrick = "半折耳"
    case round = "圓耳"
    
    public var title: String {
        switch self {
        case .prick: return String(localized: "ear_type_prick", defaultValue: "直立耳")
        case .floppy: return String(localized: "ear_type_floppy", defaultValue: "垂耳")
        case .semiPrick: return String(localized: "ear_type_semi_prick", defaultValue: "半折耳")
        case .round: return String(localized: "ear_type_round", defaultValue: "圓耳")
        }
    }
}

public enum DogMood: CaseIterable {
    case veryThirsty // 0 - 20%
    case wakingUp    // 20 - 40%
    case energizing  // 40 - 60%
    case cheerful    // 60 - 80%
    case excited     // 80 - 99%
    case fullyHydrated // 100%+
    
    public static func from(progress: Double) -> DogMood {
        switch progress {
        case ..<0.20: return .veryThirsty
        case 0.20..<0.40: return .wakingUp
        case 0.40..<0.60: return .energizing
        case 0.60..<0.80: return .cheerful
        case 0.80..<1.0: return .excited
        default: return .fullyHydrated
        }
    }
    
    public var dialogue: String {
        switch self {
        case .veryThirsty: return String(localized: "dog_mood_very_thirsty")
        case .wakingUp: return String(localized: "dog_mood_waking_up")
        case .energizing: return String(localized: "dog_mood_energizing")
        case .cheerful: return String(localized: "dog_mood_cheerful")
        case .excited: return String(localized: "dog_mood_excited")
        case .fullyHydrated: return String(localized: "dog_mood_fully_hydrated")
        }
    }
    
    public var expressionEmoji: String {
        switch self {
        case .veryThirsty: return "🥺"
        case .wakingUp: return "🐶"
        case .energizing: return "🐕"
        case .cheerful: return "✨"
        case .excited: return "🎉"
        case .fullyHydrated: return "👑"
        }
    }
}

public struct Dog: Identifiable, Hashable, Codable {
    public let id: String
    public let name: String
    public let englishName: String
    public let description: String
    public let coatColor: DogCoatColor
    public let earType: DogEarType
    public let collarColorHex: String
    public let rarity: DogRarity
    public let premiumRequired: Bool
    public let unlockedByDefault: Bool
    
    public init(
        id: String,
        name: String,
        englishName: String,
        description: String,
        coatColor: DogCoatColor,
        earType: DogEarType = .prick,
        collarColorHex: String = "E74C3C",
        rarity: DogRarity = .common,
        premiumRequired: Bool = false,
        unlockedByDefault: Bool = false
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.description = description
        self.coatColor = coatColor
        self.earType = earType
        self.collarColorHex = collarColorHex
        self.rarity = rarity
        self.premiumRequired = premiumRequired
        self.unlockedByDefault = unlockedByDefault
    }
    
    public var displayName: String {
        let key = "dog_name_\(id)"
        let fallback = Locale.current.language.languageCode?.identifier == "en" ? englishName : name
        return NSLocalizedString(key, value: fallback, comment: "")
    }
    
    public var displayDescription: String {
        let key = "dog_desc_\(id)"
        return NSLocalizedString(key, value: description, comment: "")
    }
    
    public var assetImageName: String {
        switch id {
        case "dog_yellow":
            return "DogHeroHappy"
        case "dog_black":
            return "DogBlackHero"
        case "dog_white":
            return "DogWhiteHero"
        case "dog_spotted":
            return "DogSpottedHero"
        case "dog_yellow_white":
            return "DogYellowWhiteHero"
        case "dog_black_back":
            return "DogBlackBackHero"
        default:
            switch coatColor {
            case .black:
                return "DogBlackHero"
            case .white, .cream:
                return "DogWhiteHero"
            case .spotted:
                return "DogSpottedHero"
            case .yellowWhite:
                return "DogYellowWhiteHero"
            case .blackBack, .grayWolf:
                return "DogBlackBackHero"
            default:
                return "DogHeroHappy"
            }
        }
    }
    
    public var isChibi3DStyle: Bool {
        return id == "dog_orange_chibi"
    }
}
