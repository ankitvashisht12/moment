import SwiftUI
import SwiftData

@main
struct MomentApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Empty scene - the app is managed by AppDelegate via menu bar
        // Settings window is opened programmatically
        Settings {
            EmptyView()
        }
    }
}
