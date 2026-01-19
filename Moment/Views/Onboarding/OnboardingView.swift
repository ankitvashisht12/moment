import SwiftUI

struct OnboardingView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var settingsManager: SettingsManager

    @State private var currentStep = 0

    let steps: [OnboardingStep] = [
        OnboardingStep(
            title: "Welcome to Moment",
            description: "Stay focused and track your productivity with the Pomodoro technique.",
            icon: "timer",
            color: .red
        ),
        OnboardingStep(
            title: "Focus Sessions",
            description: "Work in 25-minute intervals with short breaks. After 4 sessions, take a longer break.",
            icon: "clock",
            color: .blue
        ),
        OnboardingStep(
            title: "Track Your Apps",
            description: "See which apps you use during focus sessions. Grant Accessibility permission for window titles.",
            icon: "eye",
            color: .green
        ),
        OnboardingStep(
            title: "Organize by Project",
            description: "Tag your sessions with projects to see where your time goes.",
            icon: "folder",
            color: .purple
        ),
        OnboardingStep(
            title: "Analytics",
            description: "View detailed statistics about your focus time and productivity trends.",
            icon: "chart.bar",
            color: .orange
        )
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Content
            TabView(selection: $currentStep) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    OnboardingStepView(step: step)
                        .tag(index)
                }
            }
            .tabViewStyle(.automatic)
            .frame(height: 300)

            // Progress dots
            HStack(spacing: 8) {
                ForEach(0..<steps.count, id: \.self) { index in
                    Circle()
                        .fill(index == currentStep ? Color.accentColor : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }
            .padding()

            Divider()

            // Navigation buttons
            HStack {
                if currentStep > 0 {
                    Button("Back") {
                        withAnimation {
                            currentStep -= 1
                        }
                    }
                    .buttonStyle(.plain)
                }

                Spacer()

                if currentStep < steps.count - 1 {
                    Button("Next") {
                        withAnimation {
                            currentStep += 1
                        }
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    Button("Get Started") {
                        completeOnboarding()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .frame(width: 450, height: 420)
    }

    private func completeOnboarding() {
        settingsManager.isFirstLaunch = false
        dismiss()
    }
}

struct OnboardingStep {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

struct OnboardingStepView: View {
    let step: OnboardingStep

    var body: some View {
        VStack(spacing: 24) {
            // Icon
            Image(systemName: step.icon)
                .font(.system(size: 64))
                .foregroundColor(step.color)

            // Title
            Text(step.title)
                .font(.title)
                .fontWeight(.bold)

            // Description
            Text(step.description)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding()
    }
}

// MARK: - Permission Request View

struct PermissionRequestView: View {
    let permission: PermissionType
    let onContinue: () -> Void

    enum PermissionType {
        case accessibility
        case notifications

        var title: String {
            switch self {
            case .accessibility:
                return "Enable Accessibility"
            case .notifications:
                return "Enable Notifications"
            }
        }

        var description: String {
            switch self {
            case .accessibility:
                return "Moment needs Accessibility access to track which browser tabs and window titles you use during focus sessions. Your data stays on your Mac."
            case .notifications:
                return "Moment will notify you when sessions end and remind you to stay focused."
            }
        }

        var icon: String {
            switch self {
            case .accessibility:
                return "hand.raised"
            case .notifications:
                return "bell"
            }
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: permission.icon)
                .font(.system(size: 48))
                .foregroundColor(.accentColor)

            Text(permission.title)
                .font(.title2)
                .fontWeight(.bold)

            Text(permission.description)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: 16) {
                Button("Skip") {
                    onContinue()
                }
                .buttonStyle(.plain)

                Button("Enable") {
                    requestPermission()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(40)
    }

    private func requestPermission() {
        switch permission {
        case .accessibility:
            AccessibilityHelper.requestAccessibilityPermission()
        case .notifications:
            // Notifications are handled by NotificationManager
            break
        }
        onContinue()
    }
}

#Preview {
    OnboardingView()
        .environmentObject(SettingsManager())
}
