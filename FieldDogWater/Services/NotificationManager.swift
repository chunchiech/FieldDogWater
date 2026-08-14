//
//  NotificationManager.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import Foundation
import UserNotifications
import SwiftUI
import Combine

public struct ReminderSlot: Identifiable, Codable, Hashable {
    public var id: String
    public var hour: Int
    public var minute: Int
    public var isEnabled: Bool
    
    public init(id: String = UUID().uuidString, hour: Int, minute: Int, isEnabled: Bool = true) {
        self.id = id
        self.hour = hour
        self.minute = minute
        self.isEnabled = isEnabled
    }
    
    public var timeFormatted: String {
        String(format: "%02d:%02d", hour, minute)
    }
}

@MainActor
public final class NotificationManager: ObservableObject {
    public static let shared = NotificationManager()
    
    @Published public private(set) var isAuthorized: Bool = false
    @Published public var reminderSlots: [ReminderSlot] = [
        ReminderSlot(hour: 8, minute: 30),
        ReminderSlot(hour: 11, minute: 0),
        ReminderSlot(hour: 14, minute: 0),
        ReminderSlot(hour: 16, minute: 30),
        ReminderSlot(hour: 19, minute: 0),
        ReminderSlot(hour: 21, minute: 0)
    ]
    
    private var localizedMessages: [(title: String, body: String)] {
        [
            (String(localized: "notif_morning_title"), String(localized: "notif_morning_body")),
            (String(localized: "notif_midday_title"), String(localized: "notif_midday_body")),
            (String(localized: "notif_afternoon_title"), String(localized: "notif_afternoon_body")),
            (String(localized: "notif_evening_title"), String(localized: "notif_evening_body")),
            (String(localized: "notif_night_title"), String(localized: "notif_night_body"))
        ]
    }
    
    public init() {
        checkAuthorization()
    }
    
    public func checkAuthorization() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            Task { @MainActor in
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    public func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])
            self.isAuthorized = granted
            if granted {
                await scheduleAllReminders()
            }
            return granted
        } catch {
            print("Notification authorization error: \(error)")
            self.isAuthorized = false
            return false
        }
    }
    
    public func scheduleAllReminders() async {
        guard isAuthorized else { return }
        
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        let msgs = localizedMessages
        
        for (index, slot) in reminderSlots.enumerated() where slot.isEnabled {
            let content = UNMutableNotificationContent()
            let msg = msgs[index % msgs.count]
            content.title = msg.title
            content.body = msg.body
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = slot.hour
            dateComponents.minute = slot.minute
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(identifier: "FieldDogWater_Reminder_\(slot.id)", content: content, trigger: trigger)
            
            do {
                try await center.add(request)
            } catch {
                print("Failed to schedule notification for \(slot.timeFormatted): \(error)")
            }
        }
    }
    
    public func cancelAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    public func updateSlot(slot: ReminderSlot) async {
        if let idx = reminderSlots.firstIndex(where: { $0.id == slot.id }) {
            reminderSlots[idx] = slot
            await scheduleAllReminders()
        }
    }
}
