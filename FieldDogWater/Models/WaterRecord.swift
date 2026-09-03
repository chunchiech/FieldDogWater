//
//  WaterRecord.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import SwiftData

@Model
public final class WaterRecord {
    public var id: UUID
    public var amountML: Double
    public var timestamp: Date
    public var drinkTypeID: String?
    public var hydrationAmountML: Double
    public var note: String?
    public var drinkName: String?
    public var drinkIcon: String?
    public var hydrationFactor: Double?
    
    public init(
        id: UUID = UUID(),
        amountML: Double = 0.0,
        timestamp: Date = Date(),
        drinkTypeID: String? = "water",
        hydrationAmountML: Double? = nil,
        note: String? = nil,
        drinkName: String? = nil,
        drinkIcon: String? = nil,
        hydrationFactor: Double? = nil,
        volume: Double? = nil
    ) {
        self.id = id
        let actualAmount = volume ?? amountML
        self.amountML = actualAmount
        self.timestamp = timestamp
        self.drinkTypeID = drinkTypeID
        
        let catalogDrink = DrinkCatalog.drink(for: drinkTypeID)
        let isKnownBuiltIn = drinkTypeID != nil && DrinkCatalog.allDrinks.contains { $0.id == drinkTypeID }
        
        let resolvedFactor: Double
        if let hf = hydrationFactor {
            resolvedFactor = hf
        } else if isKnownBuiltIn {
            resolvedFactor = catalogDrink.hydrationCoefficient
        } else if let ham = hydrationAmountML, actualAmount > 0 {
            resolvedFactor = ham / actualAmount
        } else {
            resolvedFactor = 1.0
        }
        
        self.hydrationFactor = hydrationFactor ?? (isKnownBuiltIn ? catalogDrink.hydrationCoefficient : resolvedFactor)
        self.hydrationAmountML = hydrationAmountML ?? (actualAmount * resolvedFactor)
        self.note = note
        self.drinkName = drinkName
        self.drinkIcon = drinkIcon ?? (isKnownBuiltIn ? catalogDrink.icon : nil)
    }
    
    public var volume: Double {
        get { amountML }
        set { amountML = newValue }
    }
    
    public var effectiveAmount: Double {
        get { hydrationAmountML }
        set { hydrationAmountML = newValue }
    }
    
    public var displayDrinkName: String {
        if let drinkName = drinkName, !drinkName.isEmpty {
            return drinkName
        }
        return DrinkCatalog.drink(for: drinkTypeID).displayName
    }
    
    public var displayDrinkIcon: String {
        if let drinkIcon = drinkIcon, !drinkIcon.isEmpty {
            return drinkIcon
        }
        return DrinkCatalog.drink(for: drinkTypeID).icon
    }
    
    public var displayHydrationFactor: Double {
        if let factor = hydrationFactor {
            return factor
        }
        return DrinkCatalog.drink(for: drinkTypeID).hydrationCoefficient
    }
}
