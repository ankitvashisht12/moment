import Foundation
import SwiftUI
import ServiceManagement

class SettingsManager: ObservableObject {
    // MARK: - Timer Settings
    @AppStorage("workDuration") var workDuration: Int = 25
    @AppStorage("shortBreakDuration") var shortBreakDuration: Int = 5
    @AppStorage("longBreakDuration") var longBreakDuration: Int = 15
    @AppStorage("longBreakInterval") var longBreakInterval: Int = 4

    @AppStorage("autoStartBreaks") var autoStartBreaks: Bool = false
    @AppStorage("autoStartWorkSessions") var autoStartWorkSessions: Bool = false

    // MARK: - Notification Settings
    @AppStorage("enableSessionNotifications") var enableSessionNotifications: Bool = true
    @AppStorage("enableReminderNotifications") var enableReminderNotifications: Bool = true
    @AppStorage("reminderInterval") var reminderInterval: Int = 60 // minutes
    @AppStorage("notificationSound") var notificationSound: String = "default"

    // MARK: - Quiet Hours
    @AppStorage("enableQuietHours") var enableQuietHours: Bool = false
    @AppStorage("quietHoursStart") var quietHoursStart: Int = 22 // 10 PM
    @AppStorage("quietHoursEnd") var quietHoursEnd: Int = 8 // 8 AM

    // MARK: - Tracking Settings
    @AppStorage("trackingMode") var trackingMode: String = "sessionOnly" // "sessionOnly" or "alwaysOn"
    @AppStorage("trackWindowTitles") var trackWindowTitles: Bool = true

    // MARK: - Appearance Settings
    @AppStorage("menuBarDisplay") var menuBarDisplay: String = "iconAndTimer" // "iconAndTimer" or "iconOnly"
    @AppStorage("theme") var theme: String = "system" // "system", "light", "dark"

    // MARK: - General Settings
    @AppStorage("isFirstLaunch") var isFirstLaunch: Bool = true
    @AppStorage("launchAtLogin") var launchAtLogin: Bool = false {
        didSet {
            updateLaunchAtLogin()
        }
    }

    // MARK: - Computed Properties

    var isInQuietHours: Bool {
        guard enableQuietHours else { return false }

        let calendar = Calendar.current
        let now = Date()
        let hour = calendar.component(.hour, from: now)

        if quietHoursStart < quietHoursEnd {
            // Same day (e.g., 9 AM to 5 PM)
            return hour >= quietHoursStart && hour < quietHoursEnd
        } else {
            // Overnight (e.g., 10 PM to 8 AM)
            return hour >= quietHoursStart || hour < quietHoursEnd
        }
    }

    var colorScheme: ColorScheme? {
        switch theme {
        case "light": return .light
        case "dark": return .dark
        default: return nil // System
        }
    }

    // MARK: - Methods

    func duration(for sessionType: SessionType) -> Int {
        switch sessionType {
        case .work: return workDuration
        case .shortBreak: return shortBreakDuration
        case .longBreak: return longBreakDuration
        }
    }

    private func updateLaunchAtLogin() {
        do {
            if launchAtLogin {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Failed to update launch at login: \(error)")
        }
    }

    // MARK: - Reset

    func resetToDefaults() {
        workDuration = 25
        shortBreakDuration = 5
        longBreakDuration = 15
        longBreakInterval = 4
        autoStartBreaks = false
        autoStartWorkSessions = false
        enableSessionNotifications = true
        enableReminderNotifications = true
        reminderInterval = 60
        notificationSound = "default"
        enableQuietHours = false
        quietHoursStart = 22
        quietHoursEnd = 8
        trackingMode = "sessionOnly"
        trackWindowTitles = true
        menuBarDisplay = "iconAndTimer"
        theme = "system"
        launchAtLogin = false
    }
}
