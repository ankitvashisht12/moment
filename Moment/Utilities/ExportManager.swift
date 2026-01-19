import Foundation
import SwiftData
import UniformTypeIdentifiers

class ExportManager {
    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    // MARK: - Export Structures

    struct ExportData: Codable {
        let exportDate: Date
        let sessions: [SessionExport]
        let projects: [ProjectExport]
    }

    struct SessionExport: Codable {
        let id: String
        let startTime: Date
        let endTime: Date?
        let duration: Int
        let type: String
        let status: String
        let pomodoroNumber: Int
        let projectName: String?
        let notes: String?
        let apps: [AppExport]
    }

    struct AppExport: Codable {
        let name: String
        let bundleId: String
        let duration: Int
        let windowTitle: String?
    }

    struct ProjectExport: Codable {
        let id: String
        let name: String
        let color: String
        let createdDate: Date
        let isArchived: Bool
        let totalSessions: Int
        let totalMinutes: Int
    }

    // MARK: - Export Methods

    func exportToJSON(sessions: [TimerSession], projects: [Project]) -> Data? {
        let sessionExports = sessions.map { session in
            SessionExport(
                id: session.id.uuidString,
                startTime: session.startTime,
                endTime: session.endTime,
                duration: session.duration,
                type: session.sessionType,
                status: session.status,
                pomodoroNumber: session.pomodoroNumber,
                projectName: session.project?.name,
                notes: session.notes,
                apps: session.appUsageRecords.map { record in
                    AppExport(
                        name: record.appName,
                        bundleId: record.bundleIdentifier,
                        duration: record.focusedDuration,
                        windowTitle: record.windowTitle
                    )
                }
            )
        }

        let projectExports = projects.map { project in
            ProjectExport(
                id: project.id.uuidString,
                name: project.name,
                color: project.colorHex,
                createdDate: project.createdDate,
                isArchived: project.isArchived,
                totalSessions: project.totalSessions,
                totalMinutes: project.totalFocusMinutes
            )
        }

        let exportData = ExportData(
            exportDate: Date(),
            sessions: sessionExports,
            projects: projectExports
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

        return try? encoder.encode(exportData)
    }

    func exportToCSV(sessions: [TimerSession]) -> String {
        var csv = "Date,Start Time,End Time,Duration (min),Type,Status,Pomodoro #,Project,Notes,Apps Used\n"

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short

        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .short

        for session in sessions {
            let date = dateFormatter.string(from: session.startTime)
            let startTime = timeFormatter.string(from: session.startTime)
            let endTime = session.endTime.map { timeFormatter.string(from: $0) } ?? ""
            let duration = String(session.duration)
            let type = session.sessionType
            let status = session.status
            let pomodoroNumber = String(session.pomodoroNumber)
            let project = session.project?.name ?? ""
            let notes = (session.notes ?? "").replacingOccurrences(of: ",", with: ";").replacingOccurrences(of: "\n", with: " ")
            let apps = session.appUsageRecords.map { $0.appName }.joined(separator: "; ")

            csv += "\(date),\(startTime),\(endTime),\(duration),\(type),\(status),\(pomodoroNumber),\"\(project)\",\"\(notes)\",\"\(apps)\"\n"
        }

        return csv
    }

    // MARK: - Save to File

    func saveToFile(data: Data, filename: String, contentType: UTType) -> URL? {
        let fileManager = FileManager.default
        guard let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }

        let fileURL = documentsURL.appendingPathComponent(filename)

        do {
            try data.write(to: fileURL)
            return fileURL
        } catch {
            print("Failed to save export: \(error)")
            return nil
        }
    }

    func saveCSVToFile(csv: String, filename: String) -> URL? {
        guard let data = csv.data(using: .utf8) else {
            return nil
        }
        return saveToFile(data: data, filename: filename, contentType: .commaSeparatedText)
    }
}
