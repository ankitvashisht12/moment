import SwiftUI
import SwiftData
import Charts

struct AnalyticsDashboard: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \TimerSession.startTime, order: .reverse)
    private var allSessions: [TimerSession]

    @State private var selectedView: AnalyticsView = .daily

    enum AnalyticsView: String, CaseIterable {
        case daily = "Daily"
        case weekly = "Weekly"
        case monthly = "Monthly"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Analytics")
                    .font(.headline)

                Spacer()

                Picker("View", selection: $selectedView) {
                    ForEach(AnalyticsView.allCases, id: \.self) { view in
                        Text(view.rawValue).tag(view)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 200)
            }
            .padding()

            Divider()

            ScrollView {
                VStack(spacing: 20) {
                    switch selectedView {
                    case .daily:
                        DailyAnalyticsView(sessions: allSessions)
                    case .weekly:
                        WeeklyAnalyticsView(sessions: allSessions)
                    case .monthly:
                        MonthlyAnalyticsView(sessions: allSessions)
                    }
                }
                .padding()
            }
        }
    }
}

// MARK: - Daily Analytics View

struct DailyAnalyticsView: View {
    let sessions: [TimerSession]

    var todaySessions: [TimerSession] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        return sessions.filter { $0.startTime >= startOfDay && $0.isWork }
    }

    var totalFocusMinutes: Int {
        todaySessions.filter { $0.isCompleted }.reduce(0) { $0 + $1.duration }
    }

    var completedSessions: Int {
        todaySessions.filter { $0.isCompleted }.count
    }

    var currentStreak: Int {
        calculateStreak()
    }

    var body: some View {
        VStack(spacing: 20) {
            // Summary cards
            Text("Today's Summary")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 16) {
                SummaryCard(
                    title: "Focus Time",
                    value: formatDuration(totalFocusMinutes),
                    icon: "clock"
                )

                SummaryCard(
                    title: "Sessions",
                    value: "\(completedSessions)",
                    icon: "checkmark.circle"
                )

                SummaryCard(
                    title: "Streak",
                    value: "\(currentStreak) days",
                    icon: "flame"
                )
            }

            // Hourly breakdown chart
            VStack(alignment: .leading, spacing: 8) {
                Text("Hourly Breakdown")
                    .font(.headline)

                HourlyFocusChart(sessions: todaySessions)
                    .frame(height: 150)
            }

            // Top apps
            TopAppsView(sessions: todaySessions)
        }
    }

    private func formatDuration(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 {
            return "\(hours)h \(mins)m"
        }
        return "\(mins)m"
    }

    private func calculateStreak() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var currentDate = calendar.startOfDay(for: Date())

        while true {
            let dayEnd = calendar.date(byAdding: .day, value: 1, to: currentDate)!
            let hasSessions = sessions.contains { session in
                session.startTime >= currentDate &&
                session.startTime < dayEnd &&
                session.isWork &&
                session.isCompleted
            }

            if hasSessions {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            } else if currentDate < calendar.startOfDay(for: Date()) {
                break
            } else {
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            }
        }

        return streak
    }
}

// MARK: - Weekly Analytics View

struct WeeklyAnalyticsView: View {
    let sessions: [TimerSession]

    var weekSessions: [TimerSession] {
        let calendar = Calendar.current
        let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))!
        return sessions.filter { $0.startTime >= startOfWeek && $0.isWork }
    }

    var totalFocusMinutes: Int {
        weekSessions.filter { $0.isCompleted }.reduce(0) { $0 + $1.duration }
    }

    var completedSessions: Int {
        weekSessions.filter { $0.isCompleted }.count
    }

    var completionRate: Double {
        guard !weekSessions.isEmpty else { return 0 }
        return Double(completedSessions) / Double(weekSessions.count)
    }

    var body: some View {
        VStack(spacing: 20) {
            // Summary cards
            Text("This Week's Summary")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 16) {
                SummaryCard(
                    title: "Focus Time",
                    value: formatDuration(totalFocusMinutes),
                    icon: "clock"
                )

                SummaryCard(
                    title: "Sessions",
                    value: "\(completedSessions)",
                    icon: "checkmark.circle"
                )

                SummaryCard(
                    title: "Completion",
                    value: String(format: "%.0f%%", completionRate * 100),
                    icon: "chart.pie"
                )
            }

            // Daily focus chart
            VStack(alignment: .leading, spacing: 8) {
                Text("Daily Focus Time")
                    .font(.headline)

                DailyFocusChart(sessions: weekSessions)
                    .frame(height: 150)
            }

            // Project distribution
            ProjectDistributionView(sessions: weekSessions)
        }
    }

    private func formatDuration(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 {
            return "\(hours)h \(mins)m"
        }
        return "\(mins)m"
    }
}

// MARK: - Monthly Analytics View

struct MonthlyAnalyticsView: View {
    let sessions: [TimerSession]

    var monthSessions: [TimerSession] {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        return sessions.filter { $0.startTime >= startOfMonth && $0.isWork }
    }

    var totalFocusMinutes: Int {
        monthSessions.filter { $0.isCompleted }.reduce(0) { $0 + $1.duration }
    }

    var completedSessions: Int {
        monthSessions.filter { $0.isCompleted }.count
    }

    var body: some View {
        VStack(spacing: 20) {
            // Summary cards
            Text("This Month's Summary")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 16) {
                SummaryCard(
                    title: "Focus Time",
                    value: formatDuration(totalFocusMinutes),
                    icon: "clock"
                )

                SummaryCard(
                    title: "Sessions",
                    value: "\(completedSessions)",
                    icon: "checkmark.circle"
                )

                SummaryCard(
                    title: "Avg/Day",
                    value: averagePerDay,
                    icon: "chart.line.uptrend.xyaxis"
                )
            }

            // Weekly trend chart
            VStack(alignment: .leading, spacing: 8) {
                Text("Weekly Trend")
                    .font(.headline)

                WeeklyTrendChart(sessions: monthSessions)
                    .frame(height: 150)
            }

            // Top apps
            TopAppsView(sessions: monthSessions)
        }
    }

    private var averagePerDay: String {
        let calendar = Calendar.current
        let startOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))!
        let daysElapsed = calendar.dateComponents([.day], from: startOfMonth, to: Date()).day ?? 1
        let avg = totalFocusMinutes / max(daysElapsed, 1)
        return formatDuration(avg)
    }

    private func formatDuration(_ minutes: Int) -> String {
        let hours = minutes / 60
        let mins = minutes % 60
        if hours > 0 {
            return "\(hours)h \(mins)m"
        }
        return "\(mins)m"
    }
}

// MARK: - Summary Card

struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)

            Text(value)
                .font(.title2)
                .fontWeight(.semibold)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
        )
    }
}

// MARK: - Charts

struct HourlyFocusChart: View {
    let sessions: [TimerSession]

    var hourlyData: [(hour: Int, minutes: Int)] {
        let calendar = Calendar.current
        var data = Array(repeating: 0, count: 24)

        for session in sessions where session.isCompleted {
            let hour = calendar.component(.hour, from: session.startTime)
            data[hour] += session.duration
        }

        return data.enumerated().map { (hour: $0.offset, minutes: $0.element) }
    }

    var body: some View {
        Chart(hourlyData, id: \.hour) { item in
            BarMark(
                x: .value("Hour", item.hour),
                y: .value("Minutes", item.minutes)
            )
            .foregroundStyle(Color.accentColor.gradient)
        }
        .chartXAxis {
            AxisMarks(values: [6, 9, 12, 15, 18, 21]) { value in
                AxisValueLabel {
                    if let hour = value.as(Int.self) {
                        Text("\(hour)")
                    }
                }
            }
        }
    }
}

struct DailyFocusChart: View {
    let sessions: [TimerSession]

    var dailyData: [(day: String, minutes: Int)] {
        let calendar = Calendar.current
        let days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        var data = Array(repeating: 0, count: 7)

        for session in sessions where session.isCompleted {
            let weekday = calendar.component(.weekday, from: session.startTime) - 1
            data[weekday] += session.duration
        }

        return days.enumerated().map { (day: $0.element, minutes: data[$0.offset]) }
    }

    var body: some View {
        Chart(dailyData, id: \.day) { item in
            BarMark(
                x: .value("Day", item.day),
                y: .value("Minutes", item.minutes)
            )
            .foregroundStyle(Color.accentColor.gradient)
        }
    }
}

struct WeeklyTrendChart: View {
    let sessions: [TimerSession]

    var weeklyData: [(week: Int, minutes: Int)] {
        let calendar = Calendar.current
        var data: [Int: Int] = [:]

        for session in sessions where session.isCompleted {
            let week = calendar.component(.weekOfMonth, from: session.startTime)
            data[week, default: 0] += session.duration
        }

        return data.sorted { $0.key < $1.key }.map { (week: $0.key, minutes: $0.value) }
    }

    var body: some View {
        Chart(weeklyData, id: \.week) { item in
            LineMark(
                x: .value("Week", "Week \(item.week)"),
                y: .value("Minutes", item.minutes)
            )
            .foregroundStyle(Color.accentColor)

            PointMark(
                x: .value("Week", "Week \(item.week)"),
                y: .value("Minutes", item.minutes)
            )
            .foregroundStyle(Color.accentColor)
        }
    }
}

// MARK: - Top Apps View

struct TopAppsView: View {
    let sessions: [TimerSession]

    var topApps: [(name: String, duration: Int)] {
        var appDurations: [String: Int] = [:]

        for session in sessions {
            for record in session.appUsageRecords {
                appDurations[record.appName, default: 0] += record.focusedDuration
            }
        }

        return appDurations
            .sorted { $0.value > $1.value }
            .prefix(5)
            .map { (name: $0.key, duration: $0.value) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Top Apps")
                .font(.headline)

            if topApps.isEmpty {
                Text("No app data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ForEach(topApps, id: \.name) { app in
                    HStack {
                        Text(app.name)
                            .lineLimit(1)

                        Spacer()

                        Text(formatDuration(app.duration))
                            .foregroundColor(.secondary)
                    }
                    .font(.subheadline)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
        )
    }

    private func formatDuration(_ seconds: Int) -> String {
        let minutes = seconds / 60
        if minutes >= 60 {
            let hours = minutes / 60
            let mins = minutes % 60
            return "\(hours)h \(mins)m"
        }
        return "\(minutes)m"
    }
}

// MARK: - Project Distribution View

struct ProjectDistributionView: View {
    let sessions: [TimerSession]

    var projectData: [(name: String, color: Color, minutes: Int)] {
        var data: [String: (color: Color, minutes: Int)] = [:]

        for session in sessions where session.isCompleted {
            let name = session.project?.name ?? "Untagged"
            let color = session.project?.color ?? .gray
            data[name, default: (color: color, minutes: 0)].minutes += session.duration
        }

        return data.map { (name: $0.key, color: $0.value.color, minutes: $0.value.minutes) }
            .sorted { $0.minutes > $1.minutes }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Project Distribution")
                .font(.headline)

            if projectData.isEmpty {
                Text("No project data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                Chart(projectData, id: \.name) { item in
                    SectorMark(
                        angle: .value("Time", item.minutes),
                        innerRadius: .ratio(0.5),
                        angularInset: 1.5
                    )
                    .foregroundStyle(item.color)
                    .cornerRadius(4)
                }
                .frame(height: 150)

                // Legend
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(projectData.prefix(5), id: \.name) { item in
                        HStack(spacing: 8) {
                            Circle()
                                .fill(item.color)
                                .frame(width: 8, height: 8)
                            Text(item.name)
                                .font(.caption)
                            Spacer()
                            Text(formatDuration(item.minutes))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
        )
    }

    private func formatDuration(_ minutes: Int) -> String {
        if minutes >= 60 {
            let hours = minutes / 60
            let mins = minutes % 60
            return "\(hours)h \(mins)m"
        }
        return "\(minutes)m"
    }
}

#Preview {
    AnalyticsDashboard()
}
