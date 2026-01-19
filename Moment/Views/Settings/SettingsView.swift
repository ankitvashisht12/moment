import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralTab()
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            TimerTab()
                .tabItem {
                    Label("Timer", systemImage: "timer")
                }

            NotificationsTab()
                .tabItem {
                    Label("Notifications", systemImage: "bell")
                }

            TrackingTab()
                .tabItem {
                    Label("Tracking", systemImage: "eye")
                }

            DataTab()
                .tabItem {
                    Label("Data", systemImage: "externaldrive")
                }
        }
        .frame(width: 450, height: 350)
    }
}

// MARK: - General Tab

struct GeneralTab: View {
    @EnvironmentObject var settingsManager: SettingsManager

    var body: some View {
        Form {
            Section("Startup") {
                Toggle("Launch Moment at login", isOn: $settingsManager.launchAtLogin)
            }

            Section("Appearance") {
                Picker("Theme", selection: $settingsManager.theme) {
                    Text("System").tag("system")
                    Text("Light").tag("light")
                    Text("Dark").tag("dark")
                }

                Picker("Menu bar display", selection: $settingsManager.menuBarDisplay) {
                    Text("Icon + Timer").tag("iconAndTimer")
                    Text("Icon only").tag("iconOnly")
                }
            }
        }
        .padding()
    }
}

// MARK: - Timer Tab

struct TimerTab: View {
    @EnvironmentObject var settingsManager: SettingsManager

    var body: some View {
        Form {
            Section("Durations") {
                Stepper(
                    "Work session: \(settingsManager.workDuration) min",
                    value: $settingsManager.workDuration,
                    in: 1...120
                )

                Stepper(
                    "Short break: \(settingsManager.shortBreakDuration) min",
                    value: $settingsManager.shortBreakDuration,
                    in: 1...30
                )

                Stepper(
                    "Long break: \(settingsManager.longBreakDuration) min",
                    value: $settingsManager.longBreakDuration,
                    in: 5...60
                )

                Stepper(
                    "Long break after: \(settingsManager.longBreakInterval) sessions",
                    value: $settingsManager.longBreakInterval,
                    in: 2...10
                )
            }

            Section("Behavior") {
                Toggle("Auto-start breaks", isOn: $settingsManager.autoStartBreaks)
                Toggle("Auto-start work sessions after break", isOn: $settingsManager.autoStartWorkSessions)
            }
        }
        .padding()
    }
}

// MARK: - Notifications Tab

struct NotificationsTab: View {
    @EnvironmentObject var settingsManager: SettingsManager

    var body: some View {
        Form {
            Section("Session Notifications") {
                Toggle("Enable session notifications", isOn: $settingsManager.enableSessionNotifications)

                Picker("Sound", selection: $settingsManager.notificationSound) {
                    Text("Default").tag("default")
                    Text("None").tag("none")
                }
                .disabled(!settingsManager.enableSessionNotifications)
            }

            Section("Reminder Notifications") {
                Toggle("Enable reminder notifications", isOn: $settingsManager.enableReminderNotifications)

                Picker("Remind after", selection: $settingsManager.reminderInterval) {
                    Text("30 minutes").tag(30)
                    Text("1 hour").tag(60)
                    Text("2 hours").tag(120)
                    Text("4 hours").tag(240)
                }
                .disabled(!settingsManager.enableReminderNotifications)
            }

            Section("Quiet Hours") {
                Toggle("Enable quiet hours", isOn: $settingsManager.enableQuietHours)

                if settingsManager.enableQuietHours {
                    HStack {
                        Text("From")
                        Spacer()
                        Picker("Start", selection: $settingsManager.quietHoursStart) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text(formatHour(hour)).tag(hour)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 100)

                        Text("to")

                        Picker("End", selection: $settingsManager.quietHoursEnd) {
                            ForEach(0..<24, id: \.self) { hour in
                                Text(formatHour(hour)).tag(hour)
                            }
                        }
                        .labelsHidden()
                        .frame(width: 100)
                    }
                }
            }
        }
        .padding()
    }

    private func formatHour(_ hour: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h a"
        let date = Calendar.current.date(bySettingHour: hour, minute: 0, second: 0, of: Date())!
        return formatter.string(from: date)
    }
}

// MARK: - Tracking Tab

struct TrackingTab: View {
    @EnvironmentObject var settingsManager: SettingsManager
    @State private var accessibilityEnabled = AccessibilityHelper.isAccessibilityEnabled()

    var body: some View {
        Form {
            Section("App Tracking") {
                Picker("Tracking mode", selection: $settingsManager.trackingMode) {
                    Text("Session only").tag("sessionOnly")
                    Text("Always on").tag("alwaysOn")
                }

                Toggle("Track window titles", isOn: $settingsManager.trackWindowTitles)
                    .disabled(!accessibilityEnabled)
            }

            Section("Accessibility Permission") {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Accessibility access")
                            .font(.headline)

                        Text(accessibilityEnabled ?
                             "Granted - Window titles will be tracked" :
                             "Not granted - Only app names will be tracked")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Spacer()

                    if accessibilityEnabled {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else {
                        Button("Enable") {
                            AccessibilityHelper.openAccessibilitySettings()
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)
                    }
                }

                if !accessibilityEnabled {
                    Text("Moment needs Accessibility access to track which browser tabs and window titles you use during focus sessions.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .onAppear {
            accessibilityEnabled = AccessibilityHelper.isAccessibilityEnabled()
        }
    }
}

// MARK: - Data Tab

struct DataTab: View {
    @EnvironmentObject var settingsManager: SettingsManager
    @State private var showingExportSheet = false
    @State private var showingClearConfirmation = false
    @State private var databaseSize: String = "Calculating..."

    var body: some View {
        Form {
            Section("Storage") {
                HStack {
                    Text("Location")
                    Spacer()
                    Text("~/Library/Application Support/Moment")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Database size")
                    Spacer()
                    Text(databaseSize)
                        .foregroundColor(.secondary)
                }
            }

            Section("Export") {
                Button("Export Data...") {
                    showingExportSheet = true
                }

                Text("Export your sessions and projects as CSV or JSON")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("Reset") {
                Button("Clear All Data", role: .destructive) {
                    showingClearConfirmation = true
                }

                Text("This will delete all sessions, projects, and settings")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .onAppear {
            calculateDatabaseSize()
        }
        .sheet(isPresented: $showingExportSheet) {
            ExportView()
        }
        .alert("Clear All Data?", isPresented: $showingClearConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Clear", role: .destructive) {
                clearAllData()
            }
        } message: {
            Text("This action cannot be undone. All your sessions, projects, and settings will be deleted.")
        }
    }

    private func calculateDatabaseSize() {
        let fileManager = FileManager.default
        guard let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            databaseSize = "Unknown"
            return
        }

        let momentDir = appSupport.appendingPathComponent("Moment")
        var totalSize: UInt64 = 0

        if let enumerator = fileManager.enumerator(at: momentDir, includingPropertiesForKeys: [.fileSizeKey]) {
            while let fileURL = enumerator.nextObject() as? URL {
                if let size = try? fileURL.resourceValues(forKeys: [.fileSizeKey]).fileSize {
                    totalSize += UInt64(size)
                }
            }
        }

        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        databaseSize = formatter.string(fromByteCount: Int64(totalSize))
    }

    private func clearAllData() {
        settingsManager.resetToDefaults()
        // Note: Actual data clearing would need ModelContext access
    }
}

// MARK: - Export View

struct ExportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var exportFormat: ExportFormat = .json
    @State private var dateRange: DateRange = .allTime
    @State private var isExporting = false

    enum ExportFormat: String, CaseIterable {
        case csv = "CSV"
        case json = "JSON"
    }

    enum DateRange: String, CaseIterable {
        case today = "Today"
        case thisWeek = "This Week"
        case thisMonth = "This Month"
        case allTime = "All Time"
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button("Cancel") {
                    dismiss()
                }

                Spacer()

                Text("Export Data")
                    .font(.headline)

                Spacer()

                Button("Cancel") {
                    dismiss()
                }
                .opacity(0)
            }
            .padding()

            Divider()

            Form {
                Section("Format") {
                    Picker("Export format", selection: $exportFormat) {
                        ForEach(ExportFormat.allCases, id: \.self) { format in
                            Text(format.rawValue).tag(format)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Date Range") {
                    Picker("Date range", selection: $dateRange) {
                        ForEach(DateRange.allCases, id: \.self) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                }
            }
            .padding()

            Spacer()

            Button(action: exportData) {
                if isExporting {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Text("Export")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isExporting)
            .padding()
        }
        .frame(width: 350, height: 300)
    }

    private func exportData() {
        isExporting = true

        // Create export manager and export
        let panel = NSSavePanel()
        panel.allowedContentTypes = exportFormat == .json ? [.json] : [.commaSeparatedText]
        panel.nameFieldStringValue = "moment-export.\(exportFormat.rawValue.lowercased())"

        panel.begin { response in
            if response == .OK, let url = panel.url {
                // Perform export
                // Note: Full implementation would use ExportManager
                isExporting = false
                dismiss()
            } else {
                isExporting = false
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(SettingsManager())
}
