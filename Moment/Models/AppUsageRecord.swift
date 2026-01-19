import Foundation
import SwiftData
import AppKit

@Model
final class AppUsageRecord {
    var id: UUID = UUID()
    var appName: String
    var bundleIdentifier: String
    var windowTitle: String?
    var focusedDuration: Int  // in seconds
    var timestamp: Date = Date()

    // Relationship
    var session: TimerSession?

    init(
        appName: String,
        bundleIdentifier: String,
        windowTitle: String? = nil,
        focusedDuration: Int
    ) {
        self.appName = appName
        self.bundleIdentifier = bundleIdentifier
        self.windowTitle = windowTitle
        self.focusedDuration = focusedDuration
    }

    // Computed properties
    @Transient
    var formattedDuration: String {
        let minutes = focusedDuration / 60
        let seconds = focusedDuration % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        }
        return "\(seconds)s"
    }

    @Transient
    var durationMinutes: Double {
        Double(focusedDuration) / 60.0
    }

    @Transient
    var displayTitle: String {
        if let windowTitle = windowTitle, !windowTitle.isEmpty {
            return "\(appName) - \(windowTitle)"
        }
        return appName
    }

    @Transient
    var isBrowser: Bool {
        let browserBundleIds = [
            "com.google.Chrome",
            "com.apple.Safari",
            "org.mozilla.firefox",
            "company.thebrowser.Browser", // Arc
            "com.microsoft.edgemac"
        ]
        return browserBundleIds.contains(bundleIdentifier)
    }
}

// MARK: - App Icon Helper

extension AppUsageRecord {
    var appIcon: NSImage? {
        if let path = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleIdentifier)?.path {
            return NSWorkspace.shared.icon(forFile: path)
        }
        return nil
    }
}
