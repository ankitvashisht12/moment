import Foundation
import AppKit
import ApplicationServices

class AppTrackingManager: ObservableObject {
    @Published var isTracking = false
    @Published var currentAppName: String?

    private var currentAppStartTime: Date?
    private var appUsageData: [String: AppUsageInfo] = [:]
    private var workspaceObserver: NSObjectProtocol?
    private var isPaused = false

    struct AppUsageInfo {
        var bundleId: String
        var appName: String
        var windowTitle: String?
        var totalDuration: TimeInterval = 0
    }

    // MARK: - Tracking Control

    func startTracking() {
        guard !isTracking else { return }

        isTracking = true
        isPaused = false
        appUsageData = [:]
        recordCurrentApp()
        observeAppSwitches()
    }

    func pauseTracking() {
        guard isTracking && !isPaused else { return }

        isPaused = true
        recordDuration()
    }

    func resumeTracking() {
        guard isTracking && isPaused else { return }

        isPaused = false
        recordCurrentApp()
    }

    @discardableResult
    func stopTracking() -> [AppUsageRecord] {
        guard isTracking else { return [] }

        isTracking = false
        recordDuration()

        if let observer = workspaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
            workspaceObserver = nil
        }

        // Convert to AppUsageRecords
        let records = appUsageData.map { (bundleId, info) in
            AppUsageRecord(
                appName: info.appName,
                bundleIdentifier: bundleId,
                windowTitle: info.windowTitle,
                focusedDuration: Int(info.totalDuration)
            )
        }.filter { $0.focusedDuration > 0 }

        appUsageData = [:]
        currentAppName = nil

        return records
    }

    // MARK: - App Observation

    private func observeAppSwitches() {
        workspaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.handleAppSwitch(notification)
        }
    }

    private func handleAppSwitch(_ notification: Notification) {
        guard isTracking && !isPaused else { return }

        // Record time for previous app
        recordDuration()

        // Start tracking new app
        recordCurrentApp()
    }

    private func recordCurrentApp() {
        guard let app = NSWorkspace.shared.frontmostApplication else { return }

        currentAppStartTime = Date()

        let bundleId = app.bundleIdentifier ?? "unknown"
        let appName = app.localizedName ?? "Unknown"

        currentAppName = appName

        // Get window title if accessibility is enabled
        let windowTitle = getWindowTitle(for: app)

        if appUsageData[bundleId] == nil {
            appUsageData[bundleId] = AppUsageInfo(
                bundleId: bundleId,
                appName: appName,
                windowTitle: windowTitle
            )
        } else {
            // Update window title to latest
            appUsageData[bundleId]?.windowTitle = windowTitle
        }
    }

    private func recordDuration() {
        guard let startTime = currentAppStartTime,
              let app = NSWorkspace.shared.frontmostApplication,
              let bundleId = app.bundleIdentifier else {
            return
        }

        let duration = Date().timeIntervalSince(startTime)

        if appUsageData[bundleId] != nil {
            appUsageData[bundleId]?.totalDuration += duration
        }

        currentAppStartTime = nil
    }

    // MARK: - Window Title Tracking

    private func getWindowTitle(for app: NSRunningApplication) -> String? {
        guard AccessibilityHelper.isAccessibilityEnabled() else {
            return nil
        }

        let axApp = AXUIElementCreateApplication(app.processIdentifier)

        var windows: AnyObject?
        let result = AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &windows)

        guard result == .success,
              let windowArray = windows as? [AXUIElement],
              let frontWindow = windowArray.first else {
            return nil
        }

        var title: AnyObject?
        AXUIElementCopyAttributeValue(frontWindow, kAXTitleAttribute as CFString, &title)

        return title as? String
    }

    // MARK: - Browser Tab Tracking

    func getBrowserTabTitle(for app: NSRunningApplication) -> String? {
        guard AccessibilityHelper.isAccessibilityEnabled() else {
            return nil
        }

        let browserBundleIds = [
            "com.google.Chrome",
            "com.apple.Safari",
            "org.mozilla.firefox",
            "company.thebrowser.Browser", // Arc
            "com.microsoft.edgemac"
        ]

        guard let bundleId = app.bundleIdentifier,
              browserBundleIds.contains(bundleId) else {
            return getWindowTitle(for: app)
        }

        // For browsers, the window title usually contains the tab title
        return getWindowTitle(for: app)
    }

    // MARK: - App Usage Summary

    var currentUsageSummary: [(name: String, duration: TimeInterval)] {
        appUsageData.values
            .map { (name: $0.appName, duration: $0.totalDuration) }
            .sorted { $0.duration > $1.duration }
    }
}
