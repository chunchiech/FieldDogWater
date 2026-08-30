//
//  WatchConnectivityManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import WatchConnectivity
import SwiftUI
import Combine

public struct WatchHydrationData: Codable {
    public var todayAmountML: Double
    public var dailyGoalML: Double
    public var progress: Double
    public var dogName: String
    public var dogMoodText: String
    public var lastUpdated: Date
    
    public init(
        todayAmountML: Double = 0.0,
        dailyGoalML: Double = 2000.0,
        progress: Double = 0.0,
        dogName: String = "Wang Chai",
        dogMoodText: String = "Woof... feeling thirsty today...",
        lastUpdated: Date = Date()
    ) {
        self.todayAmountML = todayAmountML
        self.dailyGoalML = dailyGoalML
        self.progress = progress
        self.dogName = dogName
        self.dogMoodText = dogMoodText
        self.lastUpdated = lastUpdated
    }
}

public final class WatchConnectivityManager: NSObject, ObservableObject, WCSessionDelegate {
    public static let shared = WatchConnectivityManager()
    
    @Published public private(set) var isWatchAppInstalled: Bool = false
    @Published public private(set) var isSupported: Bool = false
    
    public var onWaterAddedFromWatch: ((Double, String?) -> Void)?
    
    public override init() {
        super.init()
        if WCSession.isSupported() {
            self.isSupported = true
            let session = WCSession.default
            session.delegate = self
            session.activate()
        }
    }
    
    public func sendHydrationUpdate(data: WatchHydrationData) {
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else { return }
        
        let payload: [String: Any] = [
            "todayAmountML": data.todayAmountML,
            "dailyGoalML": data.dailyGoalML,
            "progress": data.progress,
            "dogName": data.dogName,
            "dogMoodText": data.dogMoodText,
            "timestamp": data.lastUpdated.timeIntervalSince1970
        ]
        
        do {
            try session.updateApplicationContext(payload)
        } catch {
            print("Failed to send application context to Watch: \(error.localizedDescription)")
        }
    }
    
    // MARK: - WCSessionDelegate
    
    public func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        DispatchQueue.main.async {
            self.isWatchAppInstalled = session.isWatchAppInstalled
        }
    }
    
    public func sessionDidBecomeInactive(_ session: WCSession) {}
    
    public func sessionDidDeactivate(_ session: WCSession) {
        WCSession.default.activate()
    }
    
    public func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        if let amount = message["addWaterML"] as? Double {
            let drinkType = message["drinkTypeID"] as? String
            DispatchQueue.main.async {
                self.onWaterAddedFromWatch?(amount, drinkType)
            }
            replyHandler(["success": true])
        } else {
            replyHandler(["success": false])
        }
    }
}
