import AppKit

/// Persists the user's preferred display and resolves it at runtime.
///
/// The display is identified by its `CGDirectDisplayID`. When the saved
/// display is disconnected, the resolver falls back to the first available
/// screen (typically the built-in display) and finally `NSScreen.main`.
enum ScreenPreference {
    private static let key = "preferredDisplayID"

    // MARK: - Read / Write

    static var savedDisplayID: CGDirectDisplayID? {
        let raw = UserDefaults.standard.integer(forKey: key)
        return raw == 0 ? nil : CGDirectDisplayID(raw)
    }

    static func save(displayID: CGDirectDisplayID) {
        UserDefaults.standard.set(Int(displayID), forKey: key)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }

    // MARK: - Resolution

    /// The screen the app should target, respecting the user's choice.
    static var targetScreen: NSScreen {
        if let id = savedDisplayID, let match = screen(for: id) {
            return match
        }
        return NSScreen.screens.first ?? NSScreen.main ?? NSScreen()
    }

    // MARK: - Helpers

    static func displayID(of screen: NSScreen) -> CGDirectDisplayID? {
        screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
    }

    private static func screen(for id: CGDirectDisplayID) -> NSScreen? {
        NSScreen.screens.first { displayID(of: $0) == id }
    }
}
