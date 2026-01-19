import AppKit
import SwiftUI
import Combine

class StatusBarManager: NSObject, ObservableObject {
    private var statusItem: NSStatusItem?
    private var timerManager: TimerManager
    private var windowManager: WindowManager
    private var cancellables = Set<AnyCancellable>()

    init(timerManager: TimerManager, windowManager: WindowManager) {
        self.timerManager = timerManager
        self.windowManager = windowManager
        super.init()
        setupStatusItem()
        observeTimerChanges()
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.target = self
            button.action = #selector(statusItemClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            updateDisplay()
        }
    }

    private func observeTimerChanges() {
        // Observe timer state changes
        timerManager.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateDisplay()
            }
            .store(in: &cancellables)

        // Observe time remaining changes
        timerManager.$timeRemaining
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.updateDisplay()
            }
            .store(in: &cancellables)
    }

    private func updateDisplay() {
        guard let button = statusItem?.button else { return }

        let icon = timerManager.currentIcon
        let timeString = timerManager.formattedTimeRemaining

        // Use attributed string for better formatting
        let displayText: String
        if timerManager.state == .idle {
            displayText = icon
        } else {
            displayText = "\(icon) \(timeString)"
        }

        button.title = displayText

        // Set tooltip for additional context
        button.toolTip = timerManager.stateDescription
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        guard let event = NSApp.currentEvent else { return }

        if event.type == .rightMouseUp {
            showContextMenu()
        } else {
            windowManager.toggleWindow()
        }
    }

    private func showContextMenu() {
        let menu = NSMenu()

        // Start/Pause action
        let timerAction: NSMenuItem
        switch timerManager.state {
        case .idle:
            timerAction = NSMenuItem(title: "Start Session", action: #selector(startSession), keyEquivalent: "")
        case .paused:
            timerAction = NSMenuItem(title: "Resume", action: #selector(resumeSession), keyEquivalent: "")
        case .working, .shortBreak, .longBreak:
            timerAction = NSMenuItem(title: "Pause", action: #selector(pauseSession), keyEquivalent: "")
        }
        timerAction.target = self
        menu.addItem(timerAction)

        // Skip action (only when timer is running)
        if timerManager.state != .idle {
            let skipItem = NSMenuItem(title: "Skip", action: #selector(skipSession), keyEquivalent: "")
            skipItem.target = self
            menu.addItem(skipItem)
        }

        // Reset action (only when timer is running or paused)
        if timerManager.state != .idle {
            let resetItem = NSMenuItem(title: "Reset", action: #selector(resetSession), keyEquivalent: "")
            resetItem.target = self
            menu.addItem(resetItem)
        }

        menu.addItem(NSMenuItem.separator())

        // Current project
        if let project = timerManager.currentProject {
            let projectItem = NSMenuItem(title: "Project: \(project.name)", action: nil, keyEquivalent: "")
            projectItem.isEnabled = false
            menu.addItem(projectItem)
        }

        menu.addItem(NSMenuItem.separator())

        // Show window
        let showWindowItem = NSMenuItem(title: "Show Moment", action: #selector(showWindow), keyEquivalent: "")
        showWindowItem.target = self
        menu.addItem(showWindowItem)

        // Settings
        let settingsItem = NSMenuItem(title: "Settings...", action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        menu.addItem(NSMenuItem.separator())

        // Quit
        let quitItem = NSMenuItem(title: "Quit Moment", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        // Show the menu
        statusItem?.menu = menu
        statusItem?.button?.performClick(nil)
        statusItem?.menu = nil
    }

    @objc private func startSession() {
        timerManager.start()
    }

    @objc private func pauseSession() {
        timerManager.pause()
    }

    @objc private func resumeSession() {
        timerManager.resume()
    }

    @objc private func skipSession() {
        timerManager.skip()
    }

    @objc private func resetSession() {
        timerManager.reset()
    }

    @objc private func showWindow() {
        windowManager.showWindow()
    }

    @objc private func showSettings() {
        if let appDelegate = NSApp.delegate as? AppDelegate {
            appDelegate.showSettings()
        }
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
