import Foundation
import ApplicationServices
import AppKit

class AccessibilityHelper {
    // MARK: - Permission Status

    static func isAccessibilityEnabled() -> Bool {
        // Check if accessibility is enabled
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: false] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    static func requestAccessibilityPermission() {
        // This will prompt the user to grant accessibility permission
        let options = [kAXTrustedCheckOptionPrompt.takeRetainedValue() as String: true] as CFDictionary
        AXIsProcessTrustedWithOptions(options)
    }

    static func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: - Permission Check with Callback

    static func checkAccessibilityWithPrompt(completion: @escaping (Bool) -> Void) {
        if isAccessibilityEnabled() {
            completion(true)
            return
        }

        // Request permission
        requestAccessibilityPermission()

        // Poll for permission grant (since the prompt is async)
        var checkCount = 0
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            checkCount += 1

            if isAccessibilityEnabled() {
                timer.invalidate()
                completion(true)
            } else if checkCount >= 30 { // 30 second timeout
                timer.invalidate()
                completion(false)
            }
        }
    }

    // MARK: - Get Active Window Info

    static func getActiveWindowInfo() -> (appName: String?, windowTitle: String?, bundleId: String?)? {
        guard let frontApp = NSWorkspace.shared.frontmostApplication else {
            return nil
        }

        let appName = frontApp.localizedName
        let bundleId = frontApp.bundleIdentifier

        guard isAccessibilityEnabled() else {
            return (appName, nil, bundleId)
        }

        let axApp = AXUIElementCreateApplication(frontApp.processIdentifier)

        var focusedWindow: AnyObject?
        AXUIElementCopyAttributeValue(axApp, kAXFocusedWindowAttribute as CFString, &focusedWindow)

        var windowTitle: String?
        if let window = focusedWindow {
            var title: AnyObject?
            AXUIElementCopyAttributeValue(window as! AXUIElement, kAXTitleAttribute as CFString, &title)
            windowTitle = title as? String
        }

        return (appName, windowTitle, bundleId)
    }

    // MARK: - Browser-specific Tab Title

    static func getBrowserTabTitle(for app: NSRunningApplication) -> String? {
        guard isAccessibilityEnabled() else { return nil }

        let axApp = AXUIElementCreateApplication(app.processIdentifier)

        // Get all windows
        var windows: AnyObject?
        AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &windows)

        guard let windowList = windows as? [AXUIElement],
              let frontWindow = windowList.first else {
            return nil
        }

        var title: AnyObject?
        AXUIElementCopyAttributeValue(frontWindow, kAXTitleAttribute as CFString, &title)

        return title as? String
    }
}
