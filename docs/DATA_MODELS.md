# Data Models

## Overview

Moment uses **SwiftData** for local data persistence. All data is stored in a SQLite database on the user's Mac.

**Storage Location:**
```
~/Library/Application Support/Moment/default.store
```

## Entity Relationship Diagram

```
┌─────────────────┐       ┌─────────────────┐
│     Project     │       │  TimerSession   │
├─────────────────┤       ├─────────────────┤
│ id: UUID        │◄──────│ id: UUID        │
│ name: String    │   1:N │ startTime: Date │
│ colorHex: String│       │ endTime: Date?  │
│ createdDate     │       │ duration: Int   │
│ isArchived: Bool│       │ type: SessionType│
└─────────────────┘       │ status: Status  │
                          │ notes: String?  │
                          │ project: Project?│
                          └────────┬────────┘
                                   │
                                   │ 1:N
                                   ▼
                          ┌─────────────────┐
                          │ AppUsageRecord  │
                          ├─────────────────┤
                          │ id: UUID        │
                          │ appName: String │
                          │ bundleId: String│
                          │ windowTitle?    │
                          │ focusedDuration │
                          │ timestamp: Date │
                          │ session: Session?│
                          └─────────────────┘

┌─────────────────────┐
│  SessionAnalytics   │
├─────────────────────┤
│ id: UUID            │  (Pre-computed daily aggregates)
│ date: Date          │
│ totalSessions: Int  │
│ totalFocusMinutes   │
│ completedSessions   │
│ interruptedSessions │
│ topApps: [String]   │
│ topProject: String? │
└─────────────────────┘
```

## Model Definitions

### TimerSession

Represents a single Pomodoro session (work or break).

```swift
import Foundation
import SwiftData

@Model
final class TimerSession {
    // Primary key
    var id: UUID = UUID()

    // Timing
    var startTime: Date
    var endTime: Date?
    var duration: Int  // in minutes

    // Session info
    var sessionType: String  // "work", "shortBreak", "longBreak"
    var status: String       // "completed", "interrupted", "paused"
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
    var isCompleted: Bool {
        status == SessionStatus.completed.rawValue
    }
}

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
}

enum SessionStatus: String, Codable, CaseIterable {
    case inProgress
    case completed
    case interrupted
    case paused
}
```

### Project

Represents a project/tag for organizing sessions.

```swift
import Foundation
import SwiftData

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
    var totalSessions: Int {
        sessions.filter { $0.sessionType == SessionType.work.rawValue }.count
    }

    @Transient
    var totalFocusMinutes: Int {
        sessions
            .filter { $0.sessionType == SessionType.work.rawValue && $0.isCompleted }
            .reduce(0) { $0 + $1.duration }
    }

    @Transient
    var completionRate: Double {
        let workSessions = sessions.filter { $0.sessionType == SessionType.work.rawValue }
        guard !workSessions.isEmpty else { return 0 }
        let completed = workSessions.filter { $0.isCompleted }.count
        return Double(completed) / Double(workSessions.count)
    }
}
```

### AppUsageRecord

Tracks which apps were used during a session.

```swift
import Foundation
import SwiftData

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

    @Transient
    var formattedDuration: String {
        let minutes = focusedDuration / 60
        let seconds = focusedDuration % 60
        if minutes > 0 {
            return "\(minutes)m \(seconds)s"
        }
        return "\(seconds)s"
    }
}
```

### SessionAnalytics

Pre-computed daily aggregates for fast chart rendering.

```swift
import Foundation
import SwiftData

@Model
final class SessionAnalytics {
    var id: UUID = UUID()
    var date: Date  // Day (time component stripped)

    // Counts
    var totalSessions: Int = 0
    var completedSessions: Int = 0
    var interruptedSessions: Int = 0

    // Time
    var totalFocusMinutes: Int = 0
    var averageSessionLength: Double = 0

    // Top items (stored as JSON)
    var topAppsJSON: String = "[]"  // ["VS Code", "Chrome", "Slack"]
    var topProjectName: String?

    // Streak info
    var hadSessionToday: Bool = false

    init(date: Date) {
        self.date = Calendar.current.startOfDay(for: date)
    }

    @Transient
    var topApps: [String] {
        get {
            guard let data = topAppsJSON.data(using: .utf8),
                  let apps = try? JSONDecoder().decode([String].self, from: data)
            else { return [] }
            return apps
        }
        set {
            if let data = try? JSONEncoder().encode(newValue),
               let json = String(data: data, encoding: .utf8) {
                topAppsJSON = json
            }
        }
    }

    @Transient
    var completionRate: Double {
        guard totalSessions > 0 else { return 0 }
        return Double(completedSessions) / Double(totalSessions)
    }
}
```

## Query Examples

### Fetch Sessions for Today

```swift
import SwiftData

@Query(
    filter: #Predicate<TimerSession> { session in
        session.startTime >= Calendar.current.startOfDay(for: Date())
    },
    sort: \TimerSession.startTime,
    order: .reverse
)
var todaySessions: [TimerSession]
```

### Fetch Sessions for a Project

```swift
@Query(
    filter: #Predicate<TimerSession> { session in
        session.project?.name == "Moment App"
    },
    sort: \TimerSession.startTime
)
var projectSessions: [TimerSession]
```

### Fetch Active (Non-Archived) Projects

```swift
@Query(
    filter: #Predicate<Project> { project in
        project.isArchived == false
    },
    sort: \Project.name
)
var activeProjects: [Project]
```

### Fetch Analytics for Date Range

```swift
func fetchAnalytics(from startDate: Date, to endDate: Date) -> [SessionAnalytics] {
    let predicate = #Predicate<SessionAnalytics> { analytics in
        analytics.date >= startDate && analytics.date <= endDate
    }

    let descriptor = FetchDescriptor<SessionAnalytics>(
        predicate: predicate,
        sortBy: [SortDescriptor(\.date)]
    )

    return (try? modelContext.fetch(descriptor)) ?? []
}
```

### Aggregate: Total Focus Time This Week

```swift
func totalFocusTimeThisWeek() -> Int {
    let calendar = Calendar.current
    let startOfWeek = calendar.date(from: calendar.dateComponents(
        [.yearForWeekOfYear, .weekOfYear],
        from: Date()
    ))!

    let predicate = #Predicate<TimerSession> { session in
        session.startTime >= startOfWeek &&
        session.sessionType == "work" &&
        session.status == "completed"
    }

    let descriptor = FetchDescriptor<TimerSession>(predicate: predicate)
    let sessions = (try? modelContext.fetch(descriptor)) ?? []

    return sessions.reduce(0) { $0 + $1.duration }
}
```

## Data Operations

### Creating a New Session

```swift
func startNewSession(
    type: SessionType,
    project: Project?,
    pomodoroNumber: Int
) -> TimerSession {
    let session = TimerSession(
        startTime: Date(),
        duration: settings.duration(for: type),
        sessionType: type,
        pomodoroNumber: pomodoroNumber,
        project: project
    )

    modelContext.insert(session)
    try? modelContext.save()

    return session
}
```

### Completing a Session

```swift
func completeSession(_ session: TimerSession, appUsage: [AppUsageRecord]) {
    session.endTime = Date()
    session.status = SessionStatus.completed.rawValue

    // Add app usage records
    for record in appUsage {
        record.session = session
        session.appUsageRecords.append(record)
        modelContext.insert(record)
    }

    try? modelContext.save()

    // Update daily analytics
    updateDailyAnalytics(for: session.startTime)
}
```

### Computing Daily Analytics

```swift
func updateDailyAnalytics(for date: Date) {
    let dayStart = Calendar.current.startOfDay(for: date)
    let dayEnd = Calendar.current.date(byAdding: .day, value: 1, to: dayStart)!

    // Fetch or create analytics for this day
    let predicate = #Predicate<SessionAnalytics> { $0.date == dayStart }
    let descriptor = FetchDescriptor<SessionAnalytics>(predicate: predicate)

    var analytics: SessionAnalytics
    if let existing = try? modelContext.fetch(descriptor).first {
        analytics = existing
    } else {
        analytics = SessionAnalytics(date: dayStart)
        modelContext.insert(analytics)
    }

    // Fetch all work sessions for this day
    let sessionPredicate = #Predicate<TimerSession> { session in
        session.startTime >= dayStart &&
        session.startTime < dayEnd &&
        session.sessionType == "work"
    }
    let sessions = (try? modelContext.fetch(
        FetchDescriptor<TimerSession>(predicate: sessionPredicate)
    )) ?? []

    // Update counts
    analytics.totalSessions = sessions.count
    analytics.completedSessions = sessions.filter { $0.status == "completed" }.count
    analytics.interruptedSessions = sessions.filter { $0.status == "interrupted" }.count
    analytics.totalFocusMinutes = sessions
        .filter { $0.status == "completed" }
        .reduce(0) { $0 + $1.duration }

    if analytics.completedSessions > 0 {
        analytics.averageSessionLength = Double(analytics.totalFocusMinutes) /
            Double(analytics.completedSessions)
    }

    analytics.hadSessionToday = !sessions.isEmpty

    // Compute top apps
    let allAppRecords = sessions.flatMap { $0.appUsageRecords }
    let appTimes = Dictionary(grouping: allAppRecords, by: \.appName)
        .mapValues { $0.reduce(0) { $0 + $1.focusedDuration } }
        .sorted { $0.value > $1.value }
        .prefix(5)
        .map { $0.key }
    analytics.topApps = Array(appTimes)

    // Top project
    let projectCounts = Dictionary(grouping: sessions.compactMap { $0.project }, by: \.name)
        .mapValues { $0.count }
        .sorted { $0.value > $1.value }
    analytics.topProjectName = projectCounts.first?.key

    try? modelContext.save()
}
```

## Migration Strategy

### Versioned Schema

```swift
enum MomentSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version = .init(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [TimerSession.self, Project.self, AppUsageRecord.self, SessionAnalytics.self]
    }
}

enum MomentMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [MomentSchemaV1.self]
    }

    static var stages: [MigrationStage] {
        []  // No migrations yet
    }
}
```

### Future Migration Example

```swift
// When adding a new field in V2:
enum MomentSchemaV2: VersionedSchema {
    static var versionIdentifier: Schema.Version = .init(2, 0, 0)
    // Updated models...
}

enum MomentMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [MomentSchemaV1.self, MomentSchemaV2.self]
    }

    static var stages: [MigrationStage] {
        [migrateV1toV2]
    }

    static let migrateV1toV2 = MigrationStage.lightweight(
        fromVersion: MomentSchemaV1.self,
        toVersion: MomentSchemaV2.self
    )
}
```

## Backup & Export

### Export to JSON

```swift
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
    let projectName: String?
    let notes: String?
    let apps: [AppExport]
}

struct AppExport: Codable {
    let name: String
    let duration: Int
    let windowTitle: String?
}

func exportToJSON() -> Data? {
    let sessions = fetchAllSessions().map { session in
        SessionExport(
            id: session.id.uuidString,
            startTime: session.startTime,
            endTime: session.endTime,
            duration: session.duration,
            type: session.sessionType,
            status: session.status,
            projectName: session.project?.name,
            notes: session.notes,
            apps: session.appUsageRecords.map { record in
                AppExport(
                    name: record.appName,
                    duration: record.focusedDuration,
                    windowTitle: record.windowTitle
                )
            }
        )
    }

    let projects = fetchAllProjects().map { project in
        ProjectExport(
            name: project.name,
            color: project.colorHex
        )
    }

    let export = ExportData(
        exportDate: Date(),
        sessions: sessions,
        projects: projects
    )

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]

    return try? encoder.encode(export)
}
```
