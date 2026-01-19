import SwiftUI
import SwiftData

struct TimerView: View {
    @EnvironmentObject var timerManager: TimerManager
    @EnvironmentObject var settingsManager: SettingsManager
    @Environment(\.modelContext) private var modelContext

    @Query(filter: #Predicate<Project> { !$0.isArchived }, sort: \Project.name)
    private var projects: [Project]

    @State private var showingProjectPicker = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Session type indicator
            Text(sessionTypeText)
                .font(.headline)
                .foregroundColor(sessionColor)
                .textCase(.uppercase)
                .tracking(2)

            // Timer display
            ZStack {
                // Progress ring
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                    .frame(width: 200, height: 200)

                Circle()
                    .trim(from: 0, to: timerManager.progress)
                    .stroke(sessionColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: timerManager.progress)

                // Time display
                VStack(spacing: 4) {
                    Text(timerManager.formattedTimeRemaining)
                        .font(.system(size: 56, weight: .light, design: .monospaced))
                        .foregroundColor(.primary)

                    if timerManager.state != .idle {
                        Text(timerManager.stateDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            // Pomodoro progress dots
            PomodoroProgressDots(
                currentSession: timerManager.currentSession,
                totalSessions: settingsManager.longBreakInterval,
                isWorking: timerManager.state == .working
            )

            // Project picker
            ProjectPickerButton(
                selectedProject: timerManager.currentProject,
                projects: projects,
                isDisabled: timerManager.state == .working,
                onSelect: { project in
                    timerManager.currentProject = project
                }
            )

            // Control buttons
            TimerControls(timerManager: timerManager)

            // Notes field (only show when not idle)
            if timerManager.state != .idle || !timerManager.sessionNotes.isEmpty {
                NotesField(notes: $timerManager.sessionNotes)
            }

            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.windowBackgroundColor))
    }

    private var sessionTypeText: String {
        switch timerManager.state {
        case .idle:
            return "Ready to Focus"
        case .working:
            return "Focus Time"
        case .shortBreak:
            return "Short Break"
        case .longBreak:
            return "Long Break"
        case .paused:
            return "Paused"
        }
    }

    private var sessionColor: Color {
        switch timerManager.state {
        case .idle:
            return .gray
        case .working:
            return .red
        case .shortBreak:
            return .green
        case .longBreak:
            return .blue
        case .paused:
            return .orange
        }
    }
}

// MARK: - Pomodoro Progress Dots

struct PomodoroProgressDots: View {
    let currentSession: Int
    let totalSessions: Int
    let isWorking: Bool

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...totalSessions, id: \.self) { session in
                Circle()
                    .fill(session < currentSession ? Color.red : Color.gray.opacity(0.3))
                    .frame(width: 12, height: 12)
                    .overlay(
                        Circle()
                            .stroke(session == currentSession && isWorking ? Color.red : Color.clear, lineWidth: 2)
                    )
            }
        }
    }
}

// MARK: - Project Picker Button

struct ProjectPickerButton: View {
    let selectedProject: Project?
    let projects: [Project]
    let isDisabled: Bool
    let onSelect: (Project?) -> Void

    @State private var showingPicker = false

    var body: some View {
        Menu {
            Button("No Project") {
                onSelect(nil)
            }

            Divider()

            ForEach(projects) { project in
                Button {
                    onSelect(project)
                } label: {
                    HStack {
                        Circle()
                            .fill(project.color)
                            .frame(width: 8, height: 8)
                        Text(project.name)
                    }
                }
            }
        } label: {
            HStack {
                if let project = selectedProject {
                    Circle()
                        .fill(project.color)
                        .frame(width: 8, height: 8)
                    Text(project.name)
                } else {
                    Image(systemName: "folder")
                    Text("Select Project")
                }
                Image(systemName: "chevron.down")
                    .font(.caption)
            }
            .foregroundColor(isDisabled ? .secondary : .primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.1))
            )
        }
        .disabled(isDisabled)
    }
}

// MARK: - Timer Controls

struct TimerControls: View {
    @ObservedObject var timerManager: TimerManager

    var body: some View {
        HStack(spacing: 16) {
            switch timerManager.state {
            case .idle:
                Button(action: timerManager.start) {
                    Label("Start", systemImage: "play.fill")
                        .frame(width: 120)
                }
                .buttonStyle(PrimaryButtonStyle())

            case .working, .shortBreak, .longBreak:
                Button(action: timerManager.pause) {
                    Label("Pause", systemImage: "pause.fill")
                        .frame(width: 100)
                }
                .buttonStyle(SecondaryButtonStyle())

                Button(action: timerManager.skip) {
                    Label("Skip", systemImage: "forward.fill")
                        .frame(width: 100)
                }
                .buttonStyle(SecondaryButtonStyle())

            case .paused:
                Button(action: timerManager.resume) {
                    Label("Resume", systemImage: "play.fill")
                        .frame(width: 100)
                }
                .buttonStyle(PrimaryButtonStyle())

                Button(action: timerManager.reset) {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .frame(width: 100)
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
    }
}

// MARK: - Notes Field

struct NotesField: View {
    @Binding var notes: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Notes")
                .font(.caption)
                .foregroundColor(.secondary)

            TextField("What are you working on?", text: $notes, axis: .vertical)
                .textFieldStyle(.plain)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.1))
                )
                .lineLimit(2...4)
        }
        .padding(.horizontal)
    }
}

// MARK: - Button Styles

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.accentColor)
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline)
            .foregroundColor(.primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.15))
            )
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

#Preview {
    TimerView()
        .environmentObject(TimerManager(settingsManager: SettingsManager()))
        .environmentObject(SettingsManager())
        .frame(width: 400, height: 500)
}
