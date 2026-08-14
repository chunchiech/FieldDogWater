//
//  UserAchievement.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import SwiftData

@Model
public final class UserAchievement {
    public var id: String
    public var achievementID: String
    public var unlockedAt: Date
    
    public init(
        id: String = UUID().uuidString,
        achievementID: String,
        unlockedAt: Date = Date()
    ) {
        self.id = id
        self.achievementID = achievementID
        self.unlockedAt = unlockedAt
    }
}
