import SwiftUI
import SwiftData

struct SessionHistoryView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \TimerSession.startTime, order: .reverse)
    private var allSessions: [TimerSession]

    @State private var selectedFilter: DateFilter = .today
    @State private var selectedSession: TimerSession?

    enum DateFilter: String, CaseIterable {
        case today = "Today"
        case thisWeek = "This Week"
        case thisMonth = "This Month"
        case allTime = "All Time"
    }

    var filteredSessions: [TimerSession] {
        let calendar = Calendar.current
        let now = Date()

        switch selectedFilter {
        case .today:
            let startOfDay = calendar.startOfDay(for: now)
            return allSessions.filter { $0.startTime >= startOfDay }

        case .thisWeek:
            let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            return allSessions.filter { $0.startTime >= startOfWeek }

        case .thisMonth:
            let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
            return allSessions.filter { $0.startTime >= startOfMonth }

        case .allTime:
            return allSessions
        }
    }

    var groupedSessions: [(date: Date, sessions: [TimerSession])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredSessions) { session in
            calendar.startOfDay(for: session.startTime)
        }
        return grouped.sorted { $0.key > $1.key }.map { (date: $0.key, sessions: $0.value) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header with filter
            HStack {
                Text("Session History")
                    .font(.headline)

                Spacer()

                Picker("Filter", selection: $selectedFilter) {
                    ForEach(DateFilter.allCases, id: \.self) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 120)
            }
            .padding()

            Divider()

            if filteredSessions.isEmpty {
                EmptyHistoryView()
            } else {
                ScrollView {
                    LazyVStack(spacing: 16, pinnedViews: [.sectionHeaders]) {
                        ForEach(groupedSessions, id: \.date) { group in
                            Section {
                                ForEach(group.sessions) { session in
                                    SessionRow(session: session)
                                        .onTapGesture {
                                            selectedSession = session
                                        }
                                }
                            } header: {
                                DateHeader(date: group.date)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(item: $selectedSession) { session in
            SessionDetailView(session: session)
        }
    }
}

// MARK: - Date Header

struct DateHeader: View {
    let date: Date

    var body: some View {
        HStack {
            Text(formattedDate)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)

            Spacer()
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(Color(NSColor.windowBackgroundColor))
    }

    private var formattedDate: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

// MARK: - Session Row

struct SessionRow: View {
    let session: TimerSession

    var body: some View {
        HStack(spacing: 12) {
            // Session type icon
            Text(session.sessionTypeEnum.icon)
                .font(.title2)

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(session.formattedStartTime)
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text("•")
                        .foregroundColor(.secondary)

                    Text("\(session.duration) min")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                if let project = session.project {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(project.color)
                            .frame(width: 6, height: 6)
                        Text(project.name)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            // Status indicator
            Text(session.statusEnum.icon)
                .foregroundColor(session.isCompleted ? .green : .orange)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.05))
        )
    }
}

// MARK: - Empty History View

struct EmptyHistoryView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 48))
                .foregroundColor(.secondary)

            Text("No sessions yet")
                .font(.headline)
                .foregroundColor(.secondary)

            Text("Complete a Pomodoro session to see it here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
    }
}

// MARK: - Session Detail View

struct SessionDetailView: View {
    let session: TimerSession
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                Button("Close") {
                    dismiss()
                }
                Spacer()
                Text("Session Details")
                    .font(.headline)
                Spacer()
                Button("Close") {
                    dismiss()
                }
                .opacity(0) // Hidden, for layout balance
            }
            .padding()

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Session info
                    Group {
                        DetailRow(label: "Date", value: session.formattedDate)
                        DetailRow(label: "Time", value: timeRange)
                        DetailRow(label: "Duration", value: "\(session.duration) minutes")
                        DetailRow(label: "Type", value: session.sessionTypeEnum.displayName)
                        DetailRow(label: "Status", value: session.statusEnum.displayName)

                        if let project = session.project {
                            HStack {
                                Text("Project")
                                    .foregroundColor(.secondary)
                                Spacer()
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(project.color)
                                        .frame(width: 8, height: 8)
                                    Text(project.name)
                                }
                            }
                        }
                    }

                    Divider()

                    // App usage
                    if !session.appUsageRecords.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Apps Used")
                                .font(.headline)

                            ForEach(session.topApps) { record in
                                HStack {
                                    Text(record.appName)
                                    Spacer()
                                    Text(record.formattedDuration)
                                        .foregroundColor(.secondary)
                                }
                                .font(.subheadline)
                            }
                        }
                    }

                    // Notes
                    if let notes = session.notes, !notes.isEmpty {
                        Divider()

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes")
                                .font(.headline)

                            Text(notes)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
            }
        }
        .frame(width: 350, height: 450)
    }

    private var timeRange: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short

        let start = formatter.string(from: session.startTime)
        if let endTime = session.endTime {
            let end = formatter.string(from: endTime)
            return "\(start) - \(end)"
        }
        return start
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
        }
    }
}

#Preview {
    SessionHistoryView()
}
