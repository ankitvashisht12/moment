import Foundation
import UserNotifications

class NotificationManager: NSObject, ObservableObject {
    @Published var isAuthorized = false

    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
        checkAuthorization()
    }

    // MARK: - Permission

    func requestPermission() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, error in
            DispatchQueue.main.async {
                self?.isAuthorized = granted
            }
            if let error = error {
                print("Notification permission error: \(error)")
            }
        }
    }

    func checkAuthorization() {
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }

    // MARK: - Session Notifications

    func sendShortBreakNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Time for a break!"
        content.body = "You completed a focus session. Take a short break to recharge."
        content.sound = .default
        content.categoryIdentifier = "SESSION_COMPLETE"

        scheduleNotification(content: content, identifier: "shortBreak")
    }

    func sendLongBreakNotification(sessionsCompleted: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Amazing work! 🎉"
        content.body = "You completed \(sessionsCompleted) Pomodoros. Time for a well-deserved long break!"
        content.sound = .default
        content.categoryIdentifier = "SESSION_COMPLETE"

        scheduleNotification(content: content, identifier: "longBreak")
    }

    func sendWorkNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Break's over!"
        content.body = "Ready for another focus session?"
        content.sound = .default
        content.categoryIdentifier = "BREAK_COMPLETE"

        scheduleNotification(content: content, identifier: "workReminder")
    }

    func sendReminderNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Ready to focus?"
        content.body = "You haven't started a focus session in a while. Let's get productive!"
        content.sound = .default
        content.categoryIdentifier = "REMINDER"

        scheduleNotification(content: content, identifier: "reminder")
    }

    // MARK: - Private Methods

    private func scheduleNotification(content: UNMutableNotificationContent, identifier: String) {
        // Immediate notification (trigger in 0.1 seconds)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 0.1, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)

        center.add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }

    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
    }

    func cancelNotification(identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
    }

    // MARK: - Notification Categories

    func setupCategories() {
        let startAction = UNNotificationAction(
            identifier: "START_SESSION",
            title: "Start Session",
            options: [.foreground]
        )

        let skipAction = UNNotificationAction(
            identifier: "SKIP",
            title: "Skip",
            options: []
        )

        let sessionCategory = UNNotificationCategory(
            identifier: "SESSION_COMPLETE",
            actions: [startAction, skipAction],
            intentIdentifiers: [],
            options: []
        )

        let breakCategory = UNNotificationCategory(
            identifier: "BREAK_COMPLETE",
            actions: [startAction, skipAction],
            intentIdentifiers: [],
            options: []
        )

        let reminderCategory = UNNotificationCategory(
            identifier: "REMINDER",
            actions: [startAction],
            intentIdentifiers: [],
            options: []
        )

        center.setNotificationCategories([sessionCategory, breakCategory, reminderCategory])
    }
}

// MARK: - UNUserNotificationCenterDelegate

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Show notification even when app is in foreground
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        switch response.actionIdentifier {
        case "START_SESSION":
            // Post notification to start session
            NotificationCenter.default.post(name: .startSession, object: nil)
        case "SKIP":
            // Skip action - do nothing special
            break
        default:
            break
        }
        completionHandler()
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let startSession = Notification.Name("startSession")
}
