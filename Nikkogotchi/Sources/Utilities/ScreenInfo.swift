import AppKit

/// Utility for detecting screen geometry and notch presence.
///
/// Every query accepts an optional `NSScreen` parameter. When omitted the
/// user's preferred screen (via ``ScreenPreference``) is used automatically.
enum ScreenInfo {

    // MARK: - Notch detection

    static func hasNotch(on screen: NSScreen = ScreenPreference.targetScreen) -> Bool {
        if #available(macOS 12.0, *) {
            return screen.safeAreaInsets.top > 0
        }
        return false
    }

    // MARK: - Frame helpers

    static func screenFrame(on screen: NSScreen = ScreenPreference.targetScreen) -> NSRect {
        screen.frame
    }

    static func visibleFrame(on screen: NSScreen = ScreenPreference.targetScreen) -> NSRect {
        screen.visibleFrame
    }

    static func menuBarHeight(on screen: NSScreen = ScreenPreference.targetScreen) -> CGFloat {
        screen.frame.height - screen.visibleFrame.height - screen.visibleFrame.origin.y
    }

    // MARK: - Notch geometry

    static func notchHeight(on screen: NSScreen = ScreenPreference.targetScreen) -> CGFloat {
        if #available(macOS 12.0, *) {
            return screen.safeAreaInsets.top
        }
        return 0
    }

    static func notchWidth(on screen: NSScreen = ScreenPreference.targetScreen) -> CGFloat {
        if #available(macOS 12.0, *) {
            guard screen.safeAreaInsets.top > 0 else { return 0 }
            let leftPadding = screen.auxiliaryTopLeftArea?.width ?? 0
            let rightPadding = screen.auxiliaryTopRightArea?.width ?? 0
            return screen.frame.width - leftPadding - rightPadding
        }
        return 0
    }

    static func notchRect(on screen: NSScreen = ScreenPreference.targetScreen) -> NSRect? {
        guard hasNotch(on: screen) else { return nil }
        let frame = screenFrame(on: screen)
        let w = notchWidth(on: screen)
        let h = notchHeight(on: screen)
        guard w > 0, h > 0 else { return nil }

        let x = frame.origin.x + (frame.width - w) / 2
        let y = frame.maxY - h
        return NSRect(x: x, y: y, width: w, height: h)
    }
}
