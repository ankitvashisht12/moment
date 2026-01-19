import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var timerManager: TimerManager
    @EnvironmentObject var settingsManager: SettingsManager
    @Environment(\.modelContext) private var modelContext

    @State private var selectedTab: Tab = .timer

    enum Tab: String, CaseIterable {
        case timer = "Timer"
        case history = "History"
        case analytics = "Analytics"
        case projects = "Projects"

        var icon: String {
            switch self {
            case .timer: return "timer"
            case .history: return "clock.arrow.circlepath"
            case .analytics: return "chart.bar"
            case .projects: return "folder"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Navigation tabs
            HStack(spacing: 0) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    TabButton(
                        tab: tab,
                        isSelected: selectedTab == tab,
                        action: { selectedTab = tab }
                    )
                }

                Spacer()

                // Settings button
                Button(action: openSettings) {
                    Image(systemName: "gear")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .padding(.trailing, 16)
            }
            .padding(.vertical, 8)
            .background(Color(NSColor.windowBackgroundColor))

            Divider()

            // Content
            switch selectedTab {
            case .timer:
                TimerView()
            case .history:
                SessionHistoryView()
            case .analytics:
                AnalyticsDashboard()
            case .projects:
                ProjectListView()
            }
        }
        .frame(minWidth: 350, minHeight: 400)
    }

    private func openSettings() {
        NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
    }
}

struct TabButton: View {
    let tab: ContentView.Tab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: tab.icon)
                    .font(.system(size: 16))
                Text(tab.rawValue)
                    .font(.caption)
            }
            .foregroundColor(isSelected ? .accentColor : .secondary)
            .frame(width: 70, height: 50)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
        .environmentObject(TimerManager(settingsManager: SettingsManager()))
        .environmentObject(SettingsManager())
}
