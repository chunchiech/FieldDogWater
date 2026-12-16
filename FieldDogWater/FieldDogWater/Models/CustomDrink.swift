//
//  CustomDrink.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import SwiftData

@Model
public final class CustomDrink {
    public var id: String
    public var name: String
    public var icon: String
    public var category: String
    public var hydrationCoefficient: Double
    public var createdAt: Date
    
    public init(
        id: String = UUID().uuidString,
        name: String,
        icon: String = "cup.and.saucer.fill",
        category: String = "Custom",
        hydrationCoefficient: Double = 1.0,
        hydrationFactor: Double? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.category = category
        self.hydrationCoefficient = hydrationFactor ?? hydrationCoefficient
        self.createdAt = createdAt
    }
    
    public var hydrationFactor: Double {
        get { hydrationCoefficient }
        set { hydrationCoefficient = newValue }
    }
}
