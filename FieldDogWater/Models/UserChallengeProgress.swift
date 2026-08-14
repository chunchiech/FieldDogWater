//
//  UserChallengeProgress.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import SwiftData

@Model
public final class UserChallengeProgress {
    public var id: String
    public var challengeID: String
    public var startDate: Date
    public var currentDay: Int
    public var isCompleted: Bool
    public var completedDate: Date?
    
    public init(
        id: String = UUID().uuidString,
        challengeID: String,
        startDate: Date = Date(),
        currentDay: Int = 1,
        isCompleted: Bool = false,
        completedDate: Date? = nil
    ) {
        self.id = id
        self.challengeID = challengeID
        self.startDate = startDate
        self.currentDay = currentDay
        self.isCompleted = isCompleted
        self.completedDate = completedDate
    }
}
