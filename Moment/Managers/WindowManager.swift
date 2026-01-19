import AppKit
import SwiftUI
import SwiftData

class WindowManager: NSObject, ObservableObject {
    @Published var isWindowVisible = false

    private var mainWindow: NSWindow?
    private var timerManager: TimerManager
    private var settingsManager: SettingsManager
    private var modelContainer: ModelContainer?

    init(timerManager: TimerManager, settingsManager: SettingsManager, modelContainer: ModelContainer?) {
        self.timerManager = timerManager
        self.settingsManager = settingsManager
        self.modelContainer = modelContainer
        super.init()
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
        guard let container = modelContainer else {
            print("Error: ModelContainer is nil")
            return
        }

        let hostingView = NSHostingView(rootView:
            ContentView()
                .environmentObject(timerManager)
                .environmentObject(settingsManager)
                .modelContainer(container)
        )

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 400, height: 550),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )

        window.contentView = hostingView
        window.title = "Moment"
        window.setFrameAutosaveName("MomentMainWindow")
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.minSize = NSSize(width: 350, height: 400)
        window.maxSize = NSSize(width: 600, height: 800)

        // Center window on first launch
        window.center()

        // Set window level to float above other windows when active
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        self.mainWindow = window
    }

    func positionWindowNearStatusBar() {
        guard let window = mainWindow,
              let screen = NSScreen.main else { return }

        let screenRect = screen.visibleFrame
        let windowSize = window.frame.size

        // Position window in top-right area (near menu bar)
        let xPos = screenRect.maxX - windowSize.width - 20
        let yPos = screenRect.maxY - windowSize.height - 10

        window.setFrameOrigin(NSPoint(x: xPos, y: yPos))
    }
}

extension WindowManager: NSWindowDelegate {
    func windowWillClose(_ notification: Notification) {
        isWindowVisible = false
        // App keeps running in menu bar
    }

    func windowDidBecomeKey(_ notification: Notification) {
        isWindowVisible = true
    }

    func windowDidResignKey(_ notification: Notification) {
        // Optionally hide window when it loses focus
        // hideWindow()
    }
}
