import Foundation
import SwiftData

@Model
final class TimerSession {
    var id: UUID = UUID()

    // Timing
    var startTime: Date
    var endTime: Date?
    var duration: Int  // in minutes

    // Session info
    var sessionType: String  // "work", "shortBreak", "longBreak"
    var status: String       // "inProgress", "completed", "interrupted", "paused"
    var pomodoroNumber: Int  // 1-4, which Pomodoro in the cycle

    // Optional metadata
    var notes: String?

    // Relationships
    var project: Project?

    @Relationship(deleteRule: .cascade, inverse: \AppUsageRecord.session)
    var appUsageRecords: [AppUsageRecord] = []

    init(
        startTime: Date,
        duration: Int,
        sessionType: SessionType,
        pomodoroNumber: Int = 1,
        project: Project? = nil
    ) {
        self.startTime = startTime
        self.duration = duration
        self.sessionType = sessionType.rawValue
        self.status = SessionStatus.inProgress.rawValue
        self.pomodoroNumber = pomodoroNumber
        self.project = project
    }

    // Computed properties
    @Transient
    var actualDuration: TimeInterval? {
        guard let endTime = endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }

    @Transient
    var actualDurationMinutes: Int? {
        guard let duration = actualDuration else { return nil }
        return Int(duration / 60)
    }

    @Transient
    var isCompleted: Bool {
        status == SessionStatus.completed.rawValue
    }

    @Transient
    var isWork: Bool {
        sessionType == SessionType.work.rawValue
    }

    @Transient
    var sessionTypeEnum: SessionType {
        SessionType(rawValue: sessionType) ?? .work
    }

    @Transient
    var statusEnum: SessionStatus {
        SessionStatus(rawValue: status) ?? .inProgress
    }

    @Transient
    var formattedStartTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: startTime)
    }

    @Transient
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: startTime)
    }

    @Transient
    var topApps: [AppUsageRecord] {
        appUsageRecords.sorted { $0.focusedDuration > $1.focusedDuration }
    }
}

// MARK: - Enums

enum SessionType: String, Codable, CaseIterable {
    case work
    case shortBreak
    case longBreak

    var displayName: String {
        switch self {
        case .work: return "Work"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }

    var icon: String {
        switch self {
        case .work: return "🍅"
        case .shortBreak: return "☕"
        case .longBreak: return "🌴"
        }
    }
}

enum SessionStatus: String, Codable, CaseIterable {
    case inProgress
    case completed
    case interrupted
    case paused

    var displayName: String {
        switch self {
        case .inProgress: return "In Progress"
        case .completed: return "Completed"
        case .interrupted: return "Interrupted"
        case .paused: return "Paused"
        }
    }

    var icon: String {
        switch self {
        case .inProgress: return "▶"
        case .completed: return "✓"
        case .interrupted: return "✗"
        case .paused: return "⏸"
        }
    }
}
