import Foundation
import SwiftUI
import SwiftData
import Combine

enum TimerState: Equatable {
    case idle
    case working
    case shortBreak
    case longBreak
    case paused(previousState: PausedState)

    enum PausedState: Equatable {
        case working
        case shortBreak
        case longBreak
    }

    static func == (lhs: TimerState, rhs: TimerState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle): return true
        case (.working, .working): return true
        case (.shortBreak, .shortBreak): return true
        case (.longBreak, .longBreak): return true
        case (.paused(let a), .paused(let b)): return a == b
        default: return false
        }
    }

    var isActive: Bool {
        switch self {
        case .working, .shortBreak, .longBreak:
            return true
        default:
            return false
        }
    }

    var isBreak: Bool {
        switch self {
        case .shortBreak, .longBreak:
            return true
        case .paused(let previous):
            return previous == .shortBreak || previous == .longBreak
        default:
            return false
        }
    }
}

class TimerManager: ObservableObject {
    @Published var state: TimerState = .idle
    @Published var timeRemaining: TimeInterval = 0
    @Published var currentSession: Int = 1  // 1-4 for Pomodoro count
    @Published var currentProject: Project?
    @Published var sessionNotes: String = ""

    private var timer: Timer?
    private var settingsManager: SettingsManager
    private var sessionStartTime: Date?
    private var currentTimerSession: TimerSession?

    var notificationManager: NotificationManager?
    var appTrackingManager: AppTrackingManager?
    var modelContainer: ModelContainer?

    // State persistence keys
    private let stateKey = "timerState"
    private let timeRemainingKey = "timeRemaining"
    private let sessionCountKey = "sessionCount"
    private let sessionStartTimeKey = "sessionStartTime"

    init(settingsManager: SettingsManager) {
        self.settingsManager = settingsManager
        self.timeRemaining = TimeInterval(settingsManager.workDuration * 60)
    }

    // MARK: - Computed Properties

    var currentIcon: String {
        switch state {
        case .idle:
            return "🍅"
        case .working:
            return "🍅"
        case .shortBreak:
            return "☕"
        case .longBreak:
            return "🌴"
        case .paused:
            return "⏸️"
        }
    }

    var formattedTimeRemaining: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var stateDescription: String {
        switch state {
        case .idle:
            return "Ready to focus"
        case .working:
            return "Focus time - Session \(currentSession) of \(settingsManager.longBreakInterval)"
        case .shortBreak:
            return "Short break"
        case .longBreak:
            return "Long break - Great work!"
        case .paused(let previous):
            switch previous {
            case .working:
                return "Paused - Focus time"
            case .shortBreak:
                return "Paused - Short break"
            case .longBreak:
                return "Paused - Long break"
            }
        }
    }

    var progress: Double {
        let totalDuration: TimeInterval
        switch state {
        case .working:
            totalDuration = TimeInterval(settingsManager.workDuration * 60)
        case .shortBreak:
            totalDuration = TimeInterval(settingsManager.shortBreakDuration * 60)
        case .longBreak:
            totalDuration = TimeInterval(settingsManager.longBreakDuration * 60)
        case .paused(let previous):
            switch previous {
            case .working:
                totalDuration = TimeInterval(settingsManager.workDuration * 60)
            case .shortBreak:
                totalDuration = TimeInterval(settingsManager.shortBreakDuration * 60)
            case .longBreak:
                totalDuration = TimeInterval(settingsManager.longBreakDuration * 60)
            }
        case .idle:
            return 0
        }
        return 1.0 - (timeRemaining / totalDuration)
    }

    // MARK: - Timer Controls

    func start() {
        state = .working
        timeRemaining = TimeInterval(settingsManager.workDuration * 60)
        sessionStartTime = Date()
        startTimer()
        startNewSession()
        appTrackingManager?.startTracking()
    }

    func pause() {
        guard state.isActive else { return }
        timer?.invalidate()

        switch state {
        case .working:
            state = .paused(previousState: .working)
        case .shortBreak:
            state = .paused(previousState: .shortBreak)
        case .longBreak:
            state = .paused(previousState: .longBreak)
        default:
            break
        }

        appTrackingManager?.pauseTracking()
    }

    func resume() {
        guard case .paused(let previous) = state else { return }

        switch previous {
        case .working:
            state = .working
        case .shortBreak:
            state = .shortBreak
        case .longBreak:
            state = .longBreak
        }

        startTimer()
        appTrackingManager?.resumeTracking()
    }

    func skip() {
        timer?.invalidate()
        completeCurrentSession(interrupted: true)
    }

    func reset() {
        timer?.invalidate()

        // Mark current session as interrupted if it exists
        if let session = currentTimerSession {
            session.endTime = Date()
            session.status = SessionStatus.interrupted.rawValue
            saveSession()
        }

        appTrackingManager?.stopTracking()

        state = .idle
        timeRemaining = TimeInterval(settingsManager.workDuration * 60)
        currentSession = 1
        sessionNotes = ""
        currentTimerSession = nil
    }

    // MARK: - Private Methods

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.current.add(timer!, forMode: .common)
    }

    private func tick() {
        guard timeRemaining > 0 else {
            completeCurrentSession(interrupted: false)
            return
        }
        timeRemaining -= 1
    }

    private func startNewSession() {
        guard let container = modelContainer else { return }

        let sessionType: SessionType
        switch state {
        case .working:
            sessionType = .work
        case .shortBreak:
            sessionType = .shortBreak
        case .longBreak:
            sessionType = .longBreak
        default:
            return
        }

        let duration: Int
        switch sessionType {
        case .work:
            duration = settingsManager.workDuration
        case .shortBreak:
            duration = settingsManager.shortBreakDuration
        case .longBreak:
            duration = settingsManager.longBreakDuration
        }

        let session = TimerSession(
            startTime: Date(),
            duration: duration,
            sessionType: sessionType,
            pomodoroNumber: currentSession,
            project: currentProject
        )

        let context = ModelContext(container)
        context.insert(session)
        try? context.save()

        currentTimerSession = session
    }

    private func completeCurrentSession(interrupted: Bool) {
        timer?.invalidate()

        // Update and save current session
        if let session = currentTimerSession {
            session.endTime = Date()
            session.status = interrupted ? SessionStatus.interrupted.rawValue : SessionStatus.completed.rawValue
            session.notes = sessionNotes.isEmpty ? nil : sessionNotes

            // Get app usage records
            if let records = appTrackingManager?.stopTracking() {
                for record in records {
                    record.session = session
                    session.appUsageRecords.append(record)
                }
            }

            saveSession()
        } else {
            appTrackingManager?.stopTracking()
        }

        // Clear notes for next session
        sessionNotes = ""

        // Determine next state
        transitionToNextState()
    }

    private func transitionToNextState() {
        switch state {
        case .working, .paused(previousState: .working):
            // Send notification
            if currentSession >= settingsManager.longBreakInterval {
                notificationManager?.sendLongBreakNotification(sessionsCompleted: currentSession)
                state = .longBreak
                timeRemaining = TimeInterval(settingsManager.longBreakDuration * 60)
                currentSession = 1
            } else {
                notificationManager?.sendShortBreakNotification()
                state = .shortBreak
                timeRemaining = TimeInterval(settingsManager.shortBreakDuration * 60)
                currentSession += 1
            }

            // Auto-start break if enabled
            if settingsManager.autoStartBreaks {
                startTimer()
                startNewSession()
            } else {
                state = state == .longBreak ? .longBreak : .shortBreak
                // Don't start timer, let user decide
            }

        case .shortBreak, .longBreak, .paused(previousState: .shortBreak), .paused(previousState: .longBreak):
            notificationManager?.sendWorkNotification()
            state = .idle
            timeRemaining = TimeInterval(settingsManager.workDuration * 60)

            // Auto-start work session if enabled
            if settingsManager.autoStartWorkSessions {
                start()
            }

        case .idle:
            break
        }
    }

    private func saveSession() {
        guard let container = modelContainer else { return }
        let context = ModelContext(container)
        try? context.save()
    }

    // MARK: - State Persistence

    func saveState() {
        let defaults = UserDefaults.standard

        // Save state as string
        let stateString: String
        switch state {
        case .idle: stateString = "idle"
        case .working: stateString = "working"
        case .shortBreak: stateString = "shortBreak"
        case .longBreak: stateString = "longBreak"
        case .paused(let prev):
            switch prev {
            case .working: stateString = "paused_working"
            case .shortBreak: stateString = "paused_shortBreak"
            case .longBreak: stateString = "paused_longBreak"
            }
        }

        defaults.set(stateString, forKey: stateKey)
        defaults.set(timeRemaining, forKey: timeRemainingKey)
        defaults.set(currentSession, forKey: sessionCountKey)
        defaults.set(sessionStartTime?.timeIntervalSince1970, forKey: sessionStartTimeKey)
    }

    func restoreState() {
        let defaults = UserDefaults.standard

        guard let stateString = defaults.string(forKey: stateKey),
              stateString != "idle" else {
            return
        }

        let savedTimeRemaining = defaults.double(forKey: timeRemainingKey)
        let savedSession = defaults.integer(forKey: sessionCountKey)

        // Calculate elapsed time since save
        if let startTimeInterval = defaults.object(forKey: sessionStartTimeKey) as? TimeInterval {
            let startTime = Date(timeIntervalSince1970: startTimeInterval)
            let elapsed = Date().timeIntervalSince(startTime)

            // If too much time has passed, don't restore
            if elapsed > TimeInterval(settingsManager.workDuration * 60 * 2) {
                clearSavedState()
                return
            }

            // Adjust remaining time
            let adjustedTime = savedTimeRemaining - elapsed
            if adjustedTime <= 0 {
                // Session would have completed - start fresh
                clearSavedState()
                return
            }

            timeRemaining = adjustedTime
        } else {
            timeRemaining = savedTimeRemaining
        }

        currentSession = savedSession > 0 ? savedSession : 1

        // Restore state (but paused)
        switch stateString {
        case "working":
            state = .paused(previousState: .working)
        case "shortBreak":
            state = .paused(previousState: .shortBreak)
        case "longBreak":
            state = .paused(previousState: .longBreak)
        case "paused_working":
            state = .paused(previousState: .working)
        case "paused_shortBreak":
            state = .paused(previousState: .shortBreak)
        case "paused_longBreak":
            state = .paused(previousState: .longBreak)
        default:
            state = .idle
        }
    }

    private func clearSavedState() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: stateKey)
        defaults.removeObject(forKey: timeRemainingKey)
        defaults.removeObject(forKey: sessionCountKey)
        defaults.removeObject(forKey: sessionStartTimeKey)
    }
}
