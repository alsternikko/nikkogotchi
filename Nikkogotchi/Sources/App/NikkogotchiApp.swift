import SwiftUI

@main
struct NikkogotchiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // No visible window scene — the app lives in the notch overlay and menu bar
        Settings {
            EmptyView()
        }
    }
}
