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

    /// The physical notch height from safeAreaInsets.
    static var notchHeight: CGFloat {
        guard let screen = NSScreen.main else { return 0 }
        if #available(macOS 12.0, *) {
            return screen.safeAreaInsets.top
        }
        return 0
    }

    /// Dynamically calculated notch width using auxiliary screen areas.
    static var notchWidth: CGFloat {
        guard let screen = NSScreen.main else { return 0 }
        if #available(macOS 12.0, *) {
            guard screen.safeAreaInsets.top > 0 else { return 0 }
            let leftPadding = screen.auxiliaryTopLeftArea?.width ?? 0
            let rightPadding = screen.auxiliaryTopRightArea?.width ?? 0
            return screen.frame.width - leftPadding - rightPadding
        }
        return 0
    }

    /// The exact rectangle of the physical notch in screen coordinates, or nil on non-notch screens.
    static var notchRect: NSRect? {
        guard hasNotch else { return nil }
        let screen = screenFrame
        let w = notchWidth
        let h = notchHeight
        guard w > 0, h > 0 else { return nil }

        let x = screen.origin.x + (screen.width - w) / 2
        let y = screen.maxY - h
        return NSRect(x: x, y: y, width: w, height: h)
    }
}
