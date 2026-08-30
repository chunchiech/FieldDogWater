//
//  DrinkType.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public enum DrinkCategory: String, CaseIterable, Identifiable, Codable {
    case water = "water"
    case tea = "tea"
    case coffee = "coffee"
    case dairy = "dairy"
    case juice = "juice"
    case sparkling = "sparkling"
    case sports = "sports"
    case herbal = "herbal"
    case specialty = "specialty"
    case custom = "custom"
    
    public var id: String { rawValue }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .water: return "Water"
            case .tea: return "Tea"
            case .coffee: return "Coffee"
            case .dairy: return "Dairy & Plant-Based"
            case .juice: return "Fruit & Veggie Juice"
            case .sparkling: return "Sparkling & Soda"
            case .sports: return "Sports & Energy"
            case .herbal: return "Herbal & Wellness"
            case .specialty: return "Specialty"
            case .custom: return "Custom Drink"
            }
        }
        switch self {
        case .water: return String(localized: "drink_category_water", defaultValue: "Water")
        case .tea: return String(localized: "drink_category_tea", defaultValue: "Tea")
        case .coffee: return String(localized: "drink_category_coffee", defaultValue: "Coffee")
        case .dairy: return String(localized: "drink_category_dairy", defaultValue: "Dairy & Plant-Based")
        case .juice: return String(localized: "drink_category_juice", defaultValue: "Fruit & Veggie Juice")
        case .sparkling: return String(localized: "drink_category_sparkling", defaultValue: "Sparkling & Soda")
        case .sports: return String(localized: "drink_category_sports", defaultValue: "Sports & Energy")
        case .herbal: return String(localized: "drink_category_herbal", defaultValue: "Herbal & Wellness")
        case .specialty: return String(localized: "drink_category_specialty", defaultValue: "Specialty")
        case .custom: return String(localized: "drink_category_custom", defaultValue: "Custom Drink")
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
    public let englishDescription: String
    
    public init(
        id: String,
        name: String,
        englishName: String,
        icon: String,
        category: DrinkCategory,
        hydrationCoefficient: Double,
        premiumRequired: Bool = false,
        colorHex: String = "3399FF",
        description: String = "",
        englishDescription: String = ""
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
        self.englishDescription = englishDescription
    }
    
    public var effectiveHydrationRatio: Double {
        hydrationCoefficient
    }
    
    public var displayName: String {
        if LocaleHelper.isEnglish {
            return englishName.isEmpty ? name : englishName
        }
        let key = "drink_name_\(id)"
        return NSLocalizedString(key, value: name, comment: "")
    }
    
    public var displayDescription: String {
        if LocaleHelper.isEnglish {
            return englishDescription.isEmpty ? (description.isEmpty ? englishName : description) : englishDescription
        }
        let key = "drink_desc_\(id)"
        return NSLocalizedString(key, value: description.isEmpty ? name : description, comment: "")
    }
}
