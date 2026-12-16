//
//  Dog.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum LocaleHelper {
    /// Returns true when running in English (or non-Chinese) locale, guaranteeing zero Chinese text.
    public static var isEnglish: Bool {
        // 1. Check Bundle.main preferredLocalizations (the exact bundle localization iOS loaded for this app)
        if let bundleLang = Bundle.main.preferredLocalizations.first?.lowercased() {
            if bundleLang.hasPrefix("zh") { return false }
            if bundleLang.hasPrefix("en") { return true }
        }
        
        // 2. Check current locale language code
        let currentCode = Locale.current.language.languageCode?.identifier.lowercased() ?? ""
        if currentCode.hasPrefix("zh") { return false }
        if currentCode.hasPrefix("en") { return true }
        
        // 3. Check preferredLanguages
        if let first = Locale.preferredLanguages.first?.lowercased() {
            if first.hasPrefix("zh") { return false }
            if first.hasPrefix("en") { return true }
        }
        
        // Default to English for international App Store release
        return true
    }
    
    public static var isChinese: Bool {
        return !isEnglish
    }
}

public enum DogRarity: String, CaseIterable, Codable {
    case common = "common"
    case rare = "rare"
    case epic = "epic"
    case legendary = "legendary"
    
    public var englishTitle: String {
        switch self {
        case .common: return "Common"
        case .rare: return "Rare"
        case .epic: return "Epic"
        case .legendary: return "Legendary"
        }
    }
    
    public var chineseTitle: String {
        switch self {
        case .common: return "普通"
        case .rare: return "稀有"
        case .epic: return "史詩"
        case .legendary: return "傳奇"
        }
    }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            return englishTitle
        }
        switch self {
        case .common: return String(localized: "dog_rarity_common", defaultValue: "Common")
        case .rare: return String(localized: "dog_rarity_rare", defaultValue: "Rare")
        case .epic: return String(localized: "dog_rarity_epic", defaultValue: "Epic")
        case .legendary: return String(localized: "dog_rarity_legendary", defaultValue: "Legendary")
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
    case yellow = "yellow"
    case black = "black"
    case white = "white"
    case spotted = "spotted"
    case yellowWhite = "yellowWhite"
    case blackBack = "blackBack"
    case redBrown = "redBrown"
    case grayWolf = "grayWolf"
    case cream = "cream"
    case tigerStripe = "tigerStripe"
    
    public var englishTitle: String {
        switch self {
        case .yellow: return "Yellow"
        case .black: return "Black"
        case .white: return "White"
        case .spotted: return "Spotted"
        case .yellowWhite: return "Yellow & White"
        case .blackBack: return "Black Back"
        case .redBrown: return "Red-Brown"
        case .grayWolf: return "Wolf Gray"
        case .cream: return "Cream"
        case .tigerStripe: return "Brindle"
        }
    }
    
    public var chineseTitle: String {
        switch self {
        case .yellow: return "黃毛"
        case .black: return "黑毛"
        case .white: return "白毛"
        case .spotted: return "花斑"
        case .yellowWhite: return "黃白相間"
        case .blackBack: return "黑背黃身"
        case .redBrown: return "赤褐"
        case .grayWolf: return "灰狼色"
        case .cream: return "奶油色"
        case .tigerStripe: return "虎斑"
        }
    }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            return englishTitle
        }
        switch self {
        case .yellow: return String(localized: "coat_color_yellow", defaultValue: "Yellow")
        case .black: return String(localized: "coat_color_black", defaultValue: "Black")
        case .white: return String(localized: "coat_color_white", defaultValue: "White")
        case .spotted: return String(localized: "coat_color_spotted", defaultValue: "Spotted")
        case .yellowWhite: return String(localized: "coat_color_yellow_white", defaultValue: "Yellow & White")
        case .blackBack: return String(localized: "coat_color_black_back", defaultValue: "Black Back")
        case .redBrown: return String(localized: "coat_color_red_brown", defaultValue: "Red-Brown")
        case .grayWolf: return String(localized: "coat_color_gray_wolf", defaultValue: "Wolf Gray")
        case .cream: return String(localized: "coat_color_cream", defaultValue: "Cream")
        case .tigerStripe: return String(localized: "coat_color_tiger_stripe", defaultValue: "Brindle")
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
    case prick = "prick"
    case floppy = "floppy"
    case semiPrick = "semiPrick"
    case round = "round"
    
    public var englishTitle: String {
        switch self {
        case .prick: return "Prick Ears"
        case .floppy: return "Floppy Ears"
        case .semiPrick: return "Semi-Prick Ears"
        case .round: return "Round Ears"
        }
    }
    
    public var chineseTitle: String {
        switch self {
        case .prick: return "直立耳"
        case .floppy: return "垂耳"
        case .semiPrick: return "半折耳"
        case .round: return "圓耳"
        }
    }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            return englishTitle
        }
        switch self {
        case .prick: return String(localized: "ear_type_prick", defaultValue: "Prick Ears")
        case .floppy: return String(localized: "ear_type_floppy", defaultValue: "Floppy Ears")
        case .semiPrick: return String(localized: "ear_type_semi_prick", defaultValue: "Semi-Prick Ears")
        case .round: return String(localized: "ear_type_round", defaultValue: "Round Ears")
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
        if LocaleHelper.isEnglish {
            switch self {
            case .veryThirsty: return "So thirsty! Water please... 🥺"
            case .wakingUp: return "Good start! The field is waking up 🐶"
            case .energizing: return "Feeling energized! Keep hydrating 🐕"
            case .cheerful: return "Almost there! You are doing amazing ✨"
            case .excited: return "Just one more sip to reach today's goal! 🎉"
            case .fullyHydrated: return "Goal achieved! The golden field is shining 🌾👑"
            }
        }
        switch self {
        case .veryThirsty: return String(localized: "dog_mood_very_thirsty", defaultValue: "So thirsty! Water please... 🥺")
        case .wakingUp: return String(localized: "dog_mood_waking_up", defaultValue: "Good start! The field is waking up 🐶")
        case .energizing: return String(localized: "dog_mood_energizing", defaultValue: "Feeling energized! Keep hydrating 🐕")
        case .cheerful: return String(localized: "dog_mood_cheerful", defaultValue: "Almost there! You are doing amazing ✨")
        case .excited: return String(localized: "dog_mood_excited", defaultValue: "Just one more sip to reach today's goal! 🎉")
        case .fullyHydrated: return String(localized: "dog_mood_fully_hydrated", defaultValue: "Goal achieved! The golden field is shining 🌾👑")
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
    public let englishDescription: String
    public let coatColor: DogCoatColor
    public let earType: DogEarType
    public let collarColorHex: String
    public let rarity: DogRarity
    public let premiumRequired: Bool
    public let unlockedByDefault: Bool
    public let breed: String
    public let englishBreed: String
    public let features: String
    public let englishFeatures: String
    
    public init(
        id: String,
        name: String,
        englishName: String,
        description: String,
        englishDescription: String = "",
        coatColor: DogCoatColor,
        earType: DogEarType = .prick,
        collarColorHex: String = "E74C3C",
        rarity: DogRarity = .common,
        premiumRequired: Bool = false,
        unlockedByDefault: Bool = false,
        breed: String = "田園犬",
        englishBreed: String = "Pastoral Dog",
        features: String = "",
        englishFeatures: String = ""
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.description = description
        self.englishDescription = englishDescription
        self.coatColor = coatColor
        self.earType = earType
        self.collarColorHex = collarColorHex
        self.rarity = rarity
        self.premiumRequired = premiumRequired
        self.unlockedByDefault = unlockedByDefault
        self.breed = breed
        self.englishBreed = englishBreed
        self.features = features
        self.englishFeatures = englishFeatures
    }
    
    public var is3DCollectible: Bool {
        DogCatalog.isSpecialCollection(dogID: id)
    }
    
    public var isSpecialCollection: Bool {
        DogCatalog.isSpecialCollection(dogID: id)
    }
    
    public var isProtectedFromPenalty: Bool {
        id == "dog_white" || id == "dog_yellow" || isSpecialCollection
    }
    
    public var displayName: String {
        let key = "dog_name_\(id)"
        if LocaleHelper.isEnglish {
            let fallback = englishName.isEmpty ? name : englishName
            let localized = NSLocalizedString(key, value: fallback, comment: "")
            if !localized.isEmpty && !localized.hasPrefix("dog_name_") && localized != key {
                return localized
            }
            return fallback
        }
        let fallback = name
        let localized = NSLocalizedString(key, value: fallback, comment: "")
        if !localized.isEmpty && !localized.hasPrefix("dog_name_") && localized != key {
            return localized
        }
        return fallback
    }
    
    public var displayDescription: String {
        let key = "dog_desc_\(id)"
        if LocaleHelper.isEnglish {
            let fallback = englishDescription.isEmpty ? description : englishDescription
            let localized = NSLocalizedString(key, value: fallback, comment: "")
            if !localized.isEmpty && !localized.hasPrefix("dog_desc_") && localized != key {
                return localized
            }
            return fallback
        }
        let fallback = description
        let localized = NSLocalizedString(key, value: fallback, comment: "")
        if !localized.isEmpty && !localized.hasPrefix("dog_desc_") && localized != key {
            return localized
        }
        return fallback
    }
    
    public var displayBreed: String {
        let key = "dog_breed_\(id)"
        if LocaleHelper.isEnglish {
            let fallback = englishBreed.isEmpty ? "Pastoral Dog" : englishBreed
            let localized = NSLocalizedString(key, value: fallback, comment: "")
            if !localized.isEmpty && !localized.hasPrefix("dog_breed_") && localized != key {
                return localized
            }
            return fallback
        }
        let fallback = breed.isEmpty ? "田園犬" : breed
        let localized = NSLocalizedString(key, value: fallback, comment: "")
        if !localized.isEmpty && !localized.hasPrefix("dog_breed_") && localized != key {
            return localized
        }
        return fallback
    }
    
    public var displayFeatures: String {
        let key = "dog_features_\(id)"
        if LocaleHelper.isEnglish {
            let fallback = englishFeatures.isEmpty ? features : englishFeatures
            let localized = NSLocalizedString(key, value: fallback, comment: "")
            if !localized.isEmpty && !localized.hasPrefix("dog_features_") && localized != key {
                return localized
            }
            return fallback
        }
        let fallback = features
        let localized = NSLocalizedString(key, value: fallback, comment: "")
        if !localized.isEmpty && !localized.hasPrefix("dog_features_") && localized != key {
            return localized
        }
        return fallback
    }
    
    public var assetImageName: String {
        switch id {
        case "dog_corgi_miniature":
            return "CorgiMiniatureDollhouse"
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
}
