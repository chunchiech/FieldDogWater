//
//  DrinkType.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum DrinkCategory: String, CaseIterable, Identifiable, Codable {
    case water = "水類"
    case tea = "茶飲"
    case coffee = "咖啡"
    case dairy = "奶類與植物奶"
    case juice = "果蔬汁"
    case sparkling = "氣泡與汽水"
    case sports = "運動與補給"
    case herbal = "養生花草"
    case specialty = "特色飲品"
    case custom = "自訂飲品"
    
    public var id: String { rawValue }
    
    public var title: String {
        switch self {
        case .water: return String(localized: "drink_category_water")
        case .tea: return String(localized: "drink_category_tea")
        case .coffee: return String(localized: "drink_category_coffee")
        case .dairy: return String(localized: "drink_category_dairy")
        case .juice: return String(localized: "drink_category_juice")
        case .sparkling: return String(localized: "drink_category_sparkling")
        case .sports: return String(localized: "drink_category_sports")
        case .herbal: return String(localized: "drink_category_herbal")
        case .specialty: return String(localized: "drink_category_specialty")
        case .custom: return String(localized: "drink_category_custom")
        }
    }
    
    public var icon: String {
        switch self {
        case .water: return "drop.fill"
        case .tea: return "leaf.fill"
        case .coffee: return "cup.and.saucer.fill"
        case .dairy: return "waterbottle.fill"
        case .juice: return "wineglass.fill"
        case .sparkling: return "bubbles.and.sparkles.fill"
        case .sports: return "bolt.heart.fill"
        case .herbal: return "sparkles"
        case .specialty: return "star.fill"
        case .custom: return "pencil.circle.fill"
        }
    }
}

public struct DrinkType: Identifiable, Hashable, Codable {
    public let id: String
    public let name: String
    public let englishName: String
    public let icon: String
    public let category: DrinkCategory
    public let hydrationCoefficient: Double
    public let premiumRequired: Bool
    public let colorHex: String
    public let description: String
    
    public init(
        id: String,
        name: String,
        englishName: String,
        icon: String,
        category: DrinkCategory,
        hydrationCoefficient: Double,
        premiumRequired: Bool = false,
        colorHex: String = "3399FF",
        description: String = ""
    ) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.icon = icon
        self.category = category
        self.hydrationCoefficient = hydrationCoefficient
        self.premiumRequired = premiumRequired
        self.colorHex = colorHex
        self.description = description
    }
    
    public var effectiveHydrationRatio: Double {
        hydrationCoefficient
    }
    
    public var displayName: String {
        let key = "drink_name_\(id)"
        let fallback = Locale.current.language.languageCode?.identifier == "en" ? englishName : name
        return NSLocalizedString(key, value: fallback, comment: "")
    }
    
    public var displayDescription: String {
        description
    }
}
