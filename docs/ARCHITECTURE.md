# Technical Architecture

## Project Structure

```
Moment/
├── Moment.xcodeproj/              # Xcode project file
├── Moment/
│   ├── MomentApp.swift            # @main App entry point
│   ├── AppDelegate.swift          # NSApplicationDelegate
│   ├── Info.plist                 # App configuration
│   │
│   ├── Managers/                  # Business logic layer
│   │   ├── StatusBarManager.swift     # Menu bar icon & display
│   │   ├── WindowManager.swift        # Main window lifecycle
│   │   ├── TimerManager.swift         # Pomodoro timer logic
│   │   ├── AppTrackingManager.swift   # App usage monitoring
│   │   ├── NotificationManager.swift  # Local notifications
│   │   ├── SettingsManager.swift      # UserDefaults wrapper
│   │   └── DataManager.swift          # SwiftData operations
│   │
│   ├── Models/                    # SwiftData models
│   │   ├── TimerSession.swift
│   │   ├── Project.swift
│   │   ├── AppUsageRecord.swift
│   │   └── SessionAnalytics.swift
│   │
│   ├── Views/                     # SwiftUI views
│   │   ├── MainWindow/
│   │   │   ├── ContentView.swift      # Root view
│   │   │   ├── TimerView.swift        # Timer display & controls
│   │   │   ├── ProjectPicker.swift    # Project selection
│   │   │   └── SessionNotes.swift     # Notes input
│   │   │
│   │   ├── Analytics/
│   │   │   ├── AnalyticsDashboard.swift
│   │   │   ├── DailyView.swift
│   │   │   ├── WeeklyView.swift
│   │   │   ├── MonthlyView.swift
│   │   │   └── Charts/
│   │   │       ├── FocusTimeChart.swift
│   │   │       ├── ProjectDistributionChart.swift
│   │   │       └── AppUsageChart.swift
│   │   │
│   │   ├── History/
│   │   │   ├── SessionHistoryView.swift
│   │   │   └── SessionDetailView.swift
│   │   │
│   │   ├── Projects/
│   │   │   ├── ProjectListView.swift
│   │   │   └── ProjectEditorView.swift
│   │   │
│   │   ├── Settings/
│   │   │   ├── SettingsView.swift
│   │   │   ├── GeneralTab.swift
│   │   │   ├── TimerTab.swift
│   │   │   ├── NotificationsTab.swift
│   │   │   ├── TrackingTab.swift
│   │   │   ├── ShortcutsTab.swift
│   │   │   └── DataTab.swift
│   │   │
│   │   └── Onboarding/
│   │       ├── OnboardingView.swift
│   │       └── PermissionRequestView.swift
│   │
│   ├── Utilities/
│   │   ├── AccessibilityHelper.swift  # AX permission checks
│   │   ├── KeyboardShortcuts.swift    # Global hotkeys
│   │   ├── LaunchAtLogin.swift        # Login item management
│   │   ├── ExportManager.swift        # CSV/JSON export
│   │   └── Extensions/
│   │       ├── Date+Extensions.swift
│   │       ├── Color+Extensions.swift
│   │       └── TimeInterval+Extensions.swift
│   │
│   └── Resources/
│       ├── Assets.xcassets/
│       │   ├── AppIcon.appiconset/
│       │   └── MenuBarIcons/
│       └── Sounds/
│           └── notification.aiff
│
└── MomentTests/                   # Unit tests
    ├── TimerManagerTests.swift
    ├── DataManagerTests.swift
    └── ExportManagerTests.swift
```

## Application Lifecycle

### App Entry Point

```swift
// MomentApp.swift
import SwiftUI
import SwiftData

@main
struct MomentApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            TimerSession.self,
            Project.self,
            AppUsageRecord.self,
            SessionAnalytics.self
        ])
        let config = ModelConfiguration(isStoredInMemoryOnly: false)
        return try! ModelContainer(for: schema, configurations: [config])
    }()

    var body: some Scene {
        Settings {
            SettingsView()
        }
        .modelContainer(sharedModelContainer)
    }
}
```

### AppDelegate

```swift
// AppDelegate.swift
import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusBarManager: StatusBarManager!
    var windowManager: WindowManager!
    var timerManager: TimerManager!
    var notificationManager: NotificationManager!
    var appTrackingManager: AppTrackingManager!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from dock
        NSApp.setActivationPolicy(.accessory)

        // Initialize managers
        timerManager = TimerManager()
        notificationManager = NotificationManager()
        appTrackingManager = AppTrackingManager()
        windowManager = WindowManager(timerManager: timerManager)
        statusBarManager = StatusBarManager(
            timerManager: timerManager,
            windowManager: windowManager
        )

        // Request notification permission
        notificationManager.requestPermission()

        // Restore timer state if needed
        timerManager.restoreState()
    }

    func applicationShouldTerminateWhenLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false  // Keep running in menu bar
    }

    func applicationWillTerminate(_ notification: Notification) {
        timerManager.saveState()
    }
}
```

## Core Managers

### StatusBarManager

Manages the menu bar presence:

```swift
class StatusBarManager: ObservableObject {
    private var statusItem: NSStatusItem?
    private var timerManager: TimerManager
    private var windowManager: WindowManager

    init(timerManager: TimerManager, windowManager: WindowManager) {
        self.timerManager = timerManager
        self.windowManager = windowManager
        setupStatusItem()
        observeTimerChanges()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.target = self
            button.action = #selector(statusItemClicked)
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            updateDisplay()
        }
    }

    private func updateDisplay() {
        guard let button = statusItem?.button else { return }

        let icon = timerManager.currentIcon
        let timeString = timerManager.formattedTimeRemaining

        button.title = "\(icon) \(timeString)"
    }

    @objc func statusItemClicked(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent!

        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            windowManager.toggleWindow()
        }
    }
}
```

### TimerManager

Core Pomodoro logic:

```swift
class TimerManager: ObservableObject {
    @Published var state: TimerState = .idle
    @Published var timeRemaining: TimeInterval = 0
    @Published var currentSession: Int = 1  // 1-4 for Pomodoro count

    private var timer: Timer?
    private var settings: SettingsManager

    enum TimerState {
        case idle
        case working
        case shortBreak
        case longBreak
        case paused(previousState: TimerState)
    }

    func start() {
        state = .working
        timeRemaining = settings.workDuration
        startTimer()
        appTrackingManager?.startTracking()
    }

    func pause() {
        guard case .working = state else { return }
        timer?.invalidate()
        state = .paused(previousState: .working)
        appTrackingManager?.pauseTracking()
    }

    func resume() {
        guard case .paused(let previous) = state else { return }
        state = previous
        startTimer()
        appTrackingManager?.resumeTracking()
    }

    func skip() {
        timer?.invalidate()
        completeCurrentSession(interrupted: true)
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        timeRemaining -= 1

        if timeRemaining <= 0 {
            completeCurrentSession(interrupted: false)
        }
    }

    private func completeCurrentSession(interrupted: Bool) {
        timer?.invalidate()
        appTrackingManager?.stopTracking()

        // Save session to database
        saveSession(interrupted: interrupted)

        // Determine next state
        switch state {
        case .working:
            if currentSession >= settings.longBreakInterval {
                state = .longBreak
                timeRemaining = settings.longBreakDuration
                currentSession = 1
            } else {
                state = .shortBreak
                timeRemaining = settings.shortBreakDuration
                currentSession += 1
            }
            notificationManager?.sendBreakNotification()

        case .shortBreak, .longBreak:
            state = .idle
            notificationManager?.sendWorkNotification()

        default:
            break
        }
    }
}
```

### AppTrackingManager

Monitors app usage:

```swift
class AppTrackingManager: ObservableObject {
    private var isTracking = false
    private var currentAppStartTime: Date?
    private var appUsageData: [String: AppUsageInfo] = [:]
    private var workspaceObserver: NSObjectProtocol?

    struct AppUsageInfo {
        var bundleId: String
        var appName: String
        var windowTitle: String?
        var totalDuration: TimeInterval = 0
    }

    func startTracking() {
        guard AccessibilityHelper.isAccessibilityEnabled() else {
            // Fallback: track app names only
            startBasicTracking()
            return
        }

        isTracking = true
        recordCurrentApp()
        observeAppSwitches()
    }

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
        let windowTitle = getWindowTitle(for: app)

        if appUsageData[bundleId] == nil {
            appUsageData[bundleId] = AppUsageInfo(
                bundleId: bundleId,
                appName: appName,
                windowTitle: windowTitle
            )
        }
    }

    private func getWindowTitle(for app: NSRunningApplication) -> String? {
        // Use Accessibility API to get window title
        let axApp = AXUIElementCreateApplication(app.processIdentifier)

        var windows: AnyObject?
        AXUIElementCopyAttributeValue(axApp, kAXWindowsAttribute as CFString, &windows)

        guard let windowArray = windows as? [AXUIElement],
              let frontWindow = windowArray.first else {
            return nil
        }

        var title: AnyObject?
        AXUIElementCopyAttributeValue(frontWindow, kAXTitleAttribute as CFString, &title)

        return title as? String
    }

    func stopTracking() -> [AppUsageRecord] {
        isTracking = false
        recordDuration()

        if let observer = workspaceObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(observer)
        }

        // Convert to records and return
        return appUsageData.map { (bundleId, info) in
            AppUsageRecord(
                appName: info.appName,
                bundleIdentifier: bundleId,
                windowTitle: info.windowTitle,
                focusedDuration: Int(info.totalDuration)
            )
        }
    }
}
```

### WindowManager

Handles main window:

```swift
class WindowManager: NSObject, ObservableObject {
    @Published var isWindowVisible = false

    private var mainWindow: NSWindow?
    private var timerManager: TimerManager

    init(timerManager: TimerManager) {
        self.timerManager = timerManager
    }

    func toggleWindow() {
        if isWindowVisible {
            hideWindow()
        } else {
            showWindow()
        }
    }

    func showWindow() {
        if mainWindow == nil {
            createWindow()
        }

        mainWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        isWindowVisible = true
    }

    func hideWindow() {
        mainWindow?.orderOut(nil)
        isWindowVisible = false
    }

    private func createWindow() {
        let contentView = ContentView()
            .environmentObject(timerManager)

        let hostingController = NSHostingController(rootView: contentView)

        let window = NSWindow(contentViewController: hostingController)
        window.title = "Moment"
        window.setFrameAutosaveName("MomentMainWindow")
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.setContentSize(NSSize(width: 400, height: 500))
        window.minSize = NSSize(width: 350, height: 400)

        self.mainWindow = window
    }
}

extension WindowManager: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        isWindowVisible = false
        // App keeps running in menu bar
    }
}
```

## Data Flow

```
┌─────────────────────────────────────────────────────────────┐
│                         User Input                          │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      SwiftUI Views                          │
│  (TimerView, AnalyticsDashboard, SettingsView, etc.)       │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                        Managers                             │
│  TimerManager │ AppTrackingManager │ NotificationManager   │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      SwiftData                              │
│  ModelContainer → ModelContext → @Query                     │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    SQLite Database                          │
│            ~/Library/Application Support/Moment/            │
└─────────────────────────────────────────────────────────────┘
```

## Info.plist Configuration

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
    "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Hide from dock by default -->
    <key>LSUIElement</key>
    <true/>

    <!-- Minimum macOS version -->
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>

    <!-- Accessibility permission description -->
    <key>NSAccessibilityUsageDescription</key>
    <string>Moment needs Accessibility access to track which apps
    and browser tabs you use during focus sessions. This helps you
    understand how you spend your focus time.</string>

    <!-- App category -->
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.productivity</string>

    <!-- Copyright -->
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2025. All rights reserved.</string>
</dict>
</plist>
```

## Dependencies

### Required Frameworks (Built-in)
- SwiftUI
- SwiftData
- AppKit
- UserNotifications
- Charts
- ApplicationServices (Accessibility API)

### Optional Third-Party
| Library | Purpose | Alternative |
|---------|---------|-------------|
| MASShortcut | Global keyboard shortcuts | Custom implementation |
| LaunchAtLogin | Login item management | SMAppService |

## Thread Safety

- **Main Thread**: All UI updates, NSStatusItem, window management
- **Background**: Timer can tick on background queue, but UI updates must dispatch to main
- **SwiftData**: ModelContext is not thread-safe; use main context for UI, create new contexts for background operations

## Performance Considerations

1. **Timer Updates**: Update menu bar title only when visible/needed
2. **App Tracking**: Batch window title lookups, don't query on every tick
3. **Analytics**: Pre-compute daily aggregates, don't calculate on-demand
4. **Charts**: Limit data points, use sampling for large date ranges
