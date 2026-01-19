import AppKit
import SwiftUI
import SwiftData

class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    var statusBarManager: StatusBarManager!
    var windowManager: WindowManager!
    var timerManager: TimerManager!
    var settingsManager: SettingsManager!
    var notificationManager: NotificationManager!
    var appTrackingManager: AppTrackingManager!

    private var modelContainer: ModelContainer?
    private var settingsWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from dock - app lives in menu bar only
        NSApp.setActivationPolicy(.accessory)

        // Initialize model container
        setupModelContainer()

        // Initialize managers in dependency order
        settingsManager = SettingsManager()
        timerManager = TimerManager(settingsManager: settingsManager)
        notificationManager = NotificationManager()
        appTrackingManager = AppTrackingManager()

        // Connect managers
        timerManager.notificationManager = notificationManager
        timerManager.appTrackingManager = appTrackingManager
        timerManager.modelContainer = modelContainer

        // Initialize UI managers
        windowManager = WindowManager(
            timerManager: timerManager,
            settingsManager: settingsManager,
            modelContainer: modelContainer
        )
        statusBarManager = StatusBarManager(
            timerManager: timerManager,
            windowManager: windowManager
        )

        // Request notification permission
        notificationManager.requestPermission()

        // Restore timer state if app was quit during a session
        timerManager.restoreState()

        // Check if this is first launch
        if settingsManager.isFirstLaunch {
            windowManager.showWindow()
            settingsManager.isFirstLaunch = false
        }
    }

    private func setupModelContainer() {
        let schema = Schema([
            TimerSession.self,
            Project.self,
            AppUsageRecord.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            print("Failed to create model container: \(error)")
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep running in menu bar when window is closed
        return false
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Save timer state before quitting
        timerManager.saveState()
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }

    // MARK: - Settings Window

    func showSettings() {
        if settingsWindow == nil {
            let settingsView = SettingsView()
                .environmentObject(settingsManager)

            let hostingController = NSHostingController(rootView: settingsView)
            let window = NSWindow(contentViewController: hostingController)
            window.title = "Moment Settings"
            window.setFrameAutosaveName("MomentSettingsWindow")
            window.styleMask = [.titled, .closable]
            window.setContentSize(NSSize(width: 450, height: 350))
            window.center()

            settingsWindow = window
        }

        settingsWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
