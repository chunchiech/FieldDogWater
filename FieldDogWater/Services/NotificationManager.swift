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

public enum ReminderInterval: Int, CaseIterable, Identifiable {
    case thirtyMinutes = 30
    case oneHour = 60
    case twoHours = 120
    case threeHours = 180
    case fourHours = 240
    
    public var id: Int { rawValue }
    
    public var title: String {
        if LocaleHelper.isEnglish {
            switch self {
            case .thirtyMinutes: return "Every 30 minutes"
            case .oneHour: return "Every 1 hour"
            case .twoHours: return "Every 2 hours"
            case .threeHours: return "Every 3 hours"
            case .fourHours: return "Every 4 hours"
            }
        }
        switch self {
        case .thirtyMinutes: return String(localized: "reminder_interval_30m", defaultValue: "Every 30 minutes")
        case .oneHour: return String(localized: "reminder_interval_1h", defaultValue: "Every 1 hour")
        case .twoHours: return String(localized: "reminder_interval_2h", defaultValue: "Every 2 hours")
        case .threeHours: return String(localized: "reminder_interval_3h", defaultValue: "Every 3 hours")
        case .fourHours: return String(localized: "reminder_interval_4h", defaultValue: "Every 4 hours")
        }
    }
}

@MainActor
public final class NotificationManager: ObservableObject {
    public static let shared = NotificationManager()
    
    // MARK: - Keys for Persistence
    private let kEnabled = "fielddog_notif_enabled"
    private let kStartHour = "fielddog_notif_start_hour"
    private let kStartMinute = "fielddog_notif_start_minute"
    private let kEndHour = "fielddog_notif_end_hour"
    private let kEndMinute = "fielddog_notif_end_minute"
    private let kInterval = "fielddog_notif_interval"
    private let kQuietEnabled = "fielddog_notif_quiet_enabled"
    private let kQuietStartHour = "fielddog_notif_quiet_start_hour"
    private let kQuietStartMinute = "fielddog_notif_quiet_start_minute"
    private let kQuietEndHour = "fielddog_notif_quiet_end_hour"
    private let kQuietEndMinute = "fielddog_notif_quiet_end_minute"
    private let kRecommendedML = "fielddog_notif_recommended_ml"
    
    @Published public private(set) var isAuthorized: Bool = false
    
    @Published public var notificationsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(notificationsEnabled, forKey: kEnabled)
            if notificationsEnabled {
                if isAuthorized {
                    Task { await scheduleAllReminders() }
                }
            } else {
                cancelAllReminders()
            }
        }
    }
    
    @Published public var startTime: Date {
        didSet {
            let cal = Calendar.current
            let h = cal.component(.hour, from: startTime)
            let m = cal.component(.minute, from: startTime)
            UserDefaults.standard.set(h, forKey: kStartHour)
            UserDefaults.standard.set(m, forKey: kStartMinute)
            rebuildSlots()
            if notificationsEnabled && isAuthorized {
                Task { await scheduleAllReminders() }
            }
        }
    }
    
    @Published public var endTime: Date {
        didSet {
            let cal = Calendar.current
            let h = cal.component(.hour, from: endTime)
            let m = cal.component(.minute, from: endTime)
            UserDefaults.standard.set(h, forKey: kEndHour)
            UserDefaults.standard.set(m, forKey: kEndMinute)
            rebuildSlots()
            if notificationsEnabled && isAuthorized {
                Task { await scheduleAllReminders() }
            }
        }
    }
    
    @Published public var intervalMinutes: Int {
        didSet {
            UserDefaults.standard.set(intervalMinutes, forKey: kInterval)
            rebuildSlots()
            if notificationsEnabled && isAuthorized {
                Task { await scheduleAllReminders() }
            }
        }
    }
    
    @Published public var quietHoursEnabled: Bool {
        didSet {
            UserDefaults.standard.set(quietHoursEnabled, forKey: kQuietEnabled)
            rebuildSlots()
            if notificationsEnabled && isAuthorized {
                Task { await scheduleAllReminders() }
            }
        }
    }
    
    @Published public var quietHoursStart: Date {
        didSet {
            let cal = Calendar.current
            let h = cal.component(.hour, from: quietHoursStart)
            let m = cal.component(.minute, from: quietHoursStart)
            UserDefaults.standard.set(h, forKey: kQuietStartHour)
            UserDefaults.standard.set(m, forKey: kQuietStartMinute)
            rebuildSlots()
            if notificationsEnabled && isAuthorized {
                Task { await scheduleAllReminders() }
            }
        }
    }
    
    @Published public var quietHoursEnd: Date {
        didSet {
            let cal = Calendar.current
            let h = cal.component(.hour, from: quietHoursEnd)
            let m = cal.component(.minute, from: quietHoursEnd)
            UserDefaults.standard.set(h, forKey: kQuietEndHour)
            UserDefaults.standard.set(m, forKey: kQuietEndMinute)
            rebuildSlots()
            if notificationsEnabled && isAuthorized {
                Task { await scheduleAllReminders() }
            }
        }
    }
    
    @Published public var recommendedIntakeML: Double {
        didSet {
            UserDefaults.standard.set(recommendedIntakeML, forKey: kRecommendedML)
        }
    }
    
    @Published public var reminderSlots: [ReminderSlot] = []
    
    public init() {
        let defaults = UserDefaults.standard
        let cal = Calendar.current
        let today = Date()
        
        // 1. Enabled
        if defaults.object(forKey: kEnabled) != nil {
            self.notificationsEnabled = defaults.bool(forKey: kEnabled)
        } else {
            self.notificationsEnabled = true
        }
        
        // 2. Start Time (Default 08:00)
        let sHour = defaults.object(forKey: kStartHour) as? Int ?? 8
        let sMin = defaults.object(forKey: kStartMinute) as? Int ?? 0
        self.startTime = cal.date(bySettingHour: sHour, minute: sMin, second: 0, of: today) ?? today
        
        // 3. End Time (Default 22:00 / 10:00 PM)
        let eHour = defaults.object(forKey: kEndHour) as? Int ?? 22
        let eMin = defaults.object(forKey: kEndMinute) as? Int ?? 0
        self.endTime = cal.date(bySettingHour: eHour, minute: eMin, second: 0, of: today) ?? today
        
        // 4. Interval (Default 120 min / Every 2 hours)
        let savedInterval = defaults.object(forKey: kInterval) as? Int ?? 120
        self.intervalMinutes = savedInterval > 0 ? savedInterval : 120
        
        // 5. Quiet Hours (Default 22:00 -> 07:00)
        self.quietHoursEnabled = defaults.object(forKey: kQuietEnabled) != nil ? defaults.bool(forKey: kQuietEnabled) : true
        let qSHour = defaults.object(forKey: kQuietStartHour) as? Int ?? 22
        let qSMin = defaults.object(forKey: kQuietStartMinute) as? Int ?? 0
        self.quietHoursStart = cal.date(bySettingHour: qSHour, minute: qSMin, second: 0, of: today) ?? today
        
        let qEHour = defaults.object(forKey: kQuietEndHour) as? Int ?? 7
        let qEMin = defaults.object(forKey: kQuietEndMinute) as? Int ?? 0
        self.quietHoursEnd = cal.date(bySettingHour: qEHour, minute: qEMin, second: 0, of: today) ?? today
        
        // 6. Recommended Amount
        let savedML = defaults.double(forKey: kRecommendedML)
        self.recommendedIntakeML = savedML > 0 ? savedML : 250.0
        
        // Build initial slots
        self.rebuildSlots()
        
        checkAuthorization()
    }
    
    // MARK: - Rebuild Slots
    
    public func rebuildSlots() {
        let cal = Calendar.current
        let startH = cal.component(.hour, from: startTime)
        let startM = cal.component(.minute, from: startTime)
        let endH = cal.component(.hour, from: endTime)
        let endM = cal.component(.minute, from: endTime)
        
        let qStartH = cal.component(.hour, from: quietHoursStart)
        let qStartM = cal.component(.minute, from: quietHoursStart)
        let qEndH = cal.component(.hour, from: quietHoursEnd)
        let qEndM = cal.component(.minute, from: quietHoursEnd)
        
        var startTotal = startH * 60 + startM
        let endTotal = endH * 60 + endM
        let step = max(15, intervalMinutes)
        
        var newSlots: [ReminderSlot] = []
        
        if startTotal <= endTotal {
            while startTotal <= endTotal {
                let h = startTotal / 60
                let m = startTotal % 60
                
                let isQuiet = quietHoursEnabled && isInQuietHours(
                    hour: h, minute: m,
                    qStartH: qStartH, qStartM: qStartM,
                    qEndH: qEndH, qEndM: qEndM
                )
                
                if !isQuiet {
                    newSlots.append(ReminderSlot(hour: h, minute: m, isEnabled: true))
                }
                startTotal += step
            }
        }
        
        if newSlots.isEmpty {
            // Fallback default slots
            newSlots = [
                ReminderSlot(hour: 9, minute: 0),
                ReminderSlot(hour: 12, minute: 0),
                ReminderSlot(hour: 15, minute: 0),
                ReminderSlot(hour: 18, minute: 0),
                ReminderSlot(hour: 20, minute: 30)
            ]
        }
        
        self.reminderSlots = newSlots
    }
    
    // MARK: - Quiet Hours Helper
    
    public func isInQuietHours(
        hour: Int, minute: Int,
        qStartH: Int, qStartM: Int,
        qEndH: Int, qEndM: Int
    ) -> Bool {
        let t = hour * 60 + minute
        let s = qStartH * 60 + qStartM
        let e = qEndH * 60 + qEndM
        
        if s <= e {
            return t >= s && t < e
        } else {
            // Spans midnight (e.g. 22:00 -> 07:00)
            return t >= s || t < e
        }
    }
    
    // MARK: - Next Reminder Calculation
    
    public var nextReminderTime: Date? {
        guard notificationsEnabled && isAuthorized else { return nil }
        
        let cal = Calendar.current
        let now = Date()
        let currentH = cal.component(.hour, from: now)
        let currentM = cal.component(.minute, from: now)
        let currentTotal = currentH * 60 + currentM
        
        let activeSlots = reminderSlots.filter { $0.isEnabled }
        guard !activeSlots.isEmpty else { return nil }
        
        let sorted = activeSlots.sorted { ($0.hour * 60 + $0.minute) < ($1.hour * 60 + $1.minute) }
        
        // Check later today
        for slot in sorted {
            if (slot.hour * 60 + slot.minute) > currentTotal {
                return cal.date(bySettingHour: slot.hour, minute: slot.minute, second: 0, of: now)
            }
        }
        
        // Wrap to tomorrow's first slot
        if let first = sorted.first, let tomorrow = cal.date(byAdding: .day, value: 1, to: now) {
            return cal.date(bySettingHour: first.hour, minute: first.minute, second: 0, of: tomorrow)
        }
        
        return nil
    }
    
    public var nextReminderFormatted: String {
        guard notificationsEnabled else {
            return String(localized: "reminder_status_disabled", defaultValue: "Reminders Disabled")
        }
        guard isAuthorized else {
            return String(localized: "reminder_status_unauthorized", defaultValue: "Notifications Not Permitted")
        }
        guard let next = nextReminderTime else {
            return String(localized: "reminder_status_none", defaultValue: "Reminders Done for Today")
        }
        
        let cal = Calendar.current
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        let timeStr = formatter.string(from: next)
        
        if cal.isDateInToday(next) {
            return (LocaleHelper.isEnglish ? "Today " : String(localized: "reminder_today_at", defaultValue: "Today ")) + timeStr
        } else {
            return (LocaleHelper.isEnglish ? "Tomorrow " : String(localized: "reminder_tomorrow_at", defaultValue: "Tomorrow ")) + timeStr
        }
    }
    
    // MARK: - Authorization & Scheduling
    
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
    
    public func scheduleAllReminders(dogName: String? = nil) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        
        guard notificationsEnabled && isAuthorized else { return }
        
        let dName = dogName ?? String(localized: "dog_default_companion", defaultValue: "Puppy Companion")
        let intakeAmount = Int(recommendedIntakeML)
        
        let dynamicMessages: [(title: String, body: String)] = [
            (
                String.localizedStringWithFormat(String(localized: "notif_morning_dynamic_title", defaultValue: "%@ is waiting by the rice paddy!"), dName),
                String.localizedStringWithFormat(String(localized: "notif_morning_dynamic_body", defaultValue: "Good morning! Drink a glass of water (%lld ml) to start your day! ☀️💧"), intakeAmount)
            ),
            (
                String.localizedStringWithFormat(String(localized: "notif_midday_dynamic_title", defaultValue: "%@ brought a fresh water bowl!"), dName),
                String.localizedStringWithFormat(String(localized: "notif_midday_dynamic_body", defaultValue: "Time for midday hydration! Have %lld ml to refresh your mind. 🐾"), intakeAmount)
            ),
            (
                String.localizedStringWithFormat(String(localized: "notif_afternoon_dynamic_title", defaultValue: "%@ is wagging its tail happily!"), dName),
                String.localizedStringWithFormat(String(localized: "notif_afternoon_dynamic_body", defaultValue: "Afternoon hydration time! Drink %lld ml to keep energy high. ✨"), intakeAmount)
            ),
            (
                String.localizedStringWithFormat(String(localized: "notif_evening_dynamic_title", defaultValue: "%@ welcomes you home from the field!"), dName),
                String.localizedStringWithFormat(String(localized: "notif_evening_dynamic_body", defaultValue: "Evening is here. Take a sip of water (%lld ml) to nourish your body. 🌅"), intakeAmount)
            ),
            (
                String.localizedStringWithFormat(String(localized: "notif_night_dynamic_title", defaultValue: "%@ is curling up for bedtime..."), dName),
                String.localizedStringWithFormat(String(localized: "notif_night_dynamic_body", defaultValue: "Hydrate lightly (%lld ml) before rest for a sweet night's sleep. 🌙💤"), intakeAmount)
            )
        ]
        
        for (index, slot) in reminderSlots.enumerated() where slot.isEnabled {
            let content = UNMutableNotificationContent()
            let msg = dynamicMessages[index % dynamicMessages.count]
            content.title = msg.title
            content.body = msg.body
            content.sound = .default
            
            var dateComponents = DateComponents()
            dateComponents.hour = slot.hour
            dateComponents.minute = slot.minute
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: "FieldDogWater_Reminder_\(slot.id)_\(slot.hour)_\(slot.minute)",
                content: content,
                trigger: trigger
            )
            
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
