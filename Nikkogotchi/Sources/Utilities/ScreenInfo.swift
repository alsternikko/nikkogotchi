import AppKit

/// Utility for detecting screen geometry and notch presence
enum ScreenInfo {
    /// Whether the main screen has a physical notch (newer MacBooks)
    static var hasNotch: Bool {
        guard let screen = NSScreen.main else { return false }
        if #available(macOS 12.0, *) {
            return screen.safeAreaInsets.top > 0
        }
        return false
    }

    /// The main screen's frame
    static var screenFrame: NSRect {
        NSScreen.main?.frame ?? .zero
    }

    /// The visible frame (excluding menu bar and dock)
    static var visibleFrame: NSRect {
        NSScreen.main?.visibleFrame ?? .zero
    }

    /// The height of the menu bar
    static var menuBarHeight: CGFloat {
        guard let screen = NSScreen.main else { return 24 }
        return screen.frame.height - screen.visibleFrame.height - screen.visibleFrame.origin.y
    }

    /// Approximate width of the hardware notch (if present)
    static var notchWidth: CGFloat {
        180
    }
}
