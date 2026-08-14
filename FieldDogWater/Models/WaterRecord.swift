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
    
    public init(
        id: UUID = UUID(),
        amountML: Double,
        timestamp: Date = Date(),
        drinkTypeID: String? = "water",
        hydrationAmountML: Double? = nil,
        note: String? = nil
    ) {
        self.id = id
        self.amountML = amountML
        self.timestamp = timestamp
        self.drinkTypeID = drinkTypeID
        // If hydrationAmountML is not provided, default to amountML
        self.hydrationAmountML = hydrationAmountML ?? amountML
        self.note = note
    }
}
