import Foundation
import SwiftData
import SwiftUI

@Model
final class Project {
    var id: UUID = UUID()
    var name: String
    var colorHex: String  // e.g., "#FF5733"
    var createdDate: Date = Date()
    var isArchived: Bool = false

    // Inverse relationship
    @Relationship(inverse: \TimerSession.project)
    var sessions: [TimerSession] = []

    init(name: String, colorHex: String) {
        self.name = name
        self.colorHex = colorHex
    }

    // Computed properties
    @Transient
    var color: Color {
        Color(hex: colorHex) ?? .red
    }

    @Transient
    var totalSessions: Int {
        sessions.filter { $0.sessionType == SessionType.work.rawValue }.count
    }

    @Transient
    var completedSessions: Int {
        sessions.filter { $0.sessionType == SessionType.work.rawValue && $0.isCompleted }.count
    }

    @Transient
    var totalFocusMinutes: Int {
        sessions
            .filter { $0.sessionType == SessionType.work.rawValue && $0.isCompleted }
            .reduce(0) { $0 + $1.duration }
    }

    @Transient
    var formattedTotalTime: String {
        let hours = totalFocusMinutes / 60
        let minutes = totalFocusMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    @Transient
    var completionRate: Double {
        let workSessions = sessions.filter { $0.sessionType == SessionType.work.rawValue }
        guard !workSessions.isEmpty else { return 0 }
        let completed = workSessions.filter { $0.isCompleted }.count
        return Double(completed) / Double(workSessions.count)
    }

    @Transient
    var formattedCompletionRate: String {
        return String(format: "%.0f%%", completionRate * 100)
    }
}

// MARK: - Preset Colors

extension Project {
    static let presetColors: [String] = [
        "#E74C3C", // Red
        "#E67E22", // Orange
        "#F1C40F", // Yellow
        "#27AE60", // Green
        "#3498DB", // Blue
        "#9B59B6", // Purple
        "#1ABC9C", // Teal
        "#34495E", // Dark gray
    ]

    static func randomColor() -> String {
        presetColors.randomElement() ?? "#E74C3C"
    }
}

// MARK: - Color Extension

extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0

        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else {
            return nil
        }

        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b)
    }

    func toHex() -> String? {
        guard let components = NSColor(self).cgColor.components, components.count >= 3 else {
            return nil
        }

        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)

        return String(format: "#%02X%02X%02X", r, g, b)
    }
}
