import AppKit

/// Calculates the correct frame for the notch window based on screen geometry.
enum NotchPositioning {
    /// Calculate the collapsed (pill) frame, centered at the top of the screen.
    static func collapsedFrame() -> NSRect {
        let screen = ScreenInfo.screenFrame
        let width = Constants.Window.collapsedWidth
        let height = Constants.Window.collapsedHeight

        let x = (screen.width - width) / 2 + screen.origin.x
        let y = screen.maxY - ScreenInfo.menuBarHeight - height + (ScreenInfo.hasNotch ? 4 : 0)

        return NSRect(x: x, y: y, width: width, height: height)
    }

    /// Calculate the expanded frame, growing downward from the notch area.
    static func expandedFrame() -> NSRect {
        let screen = ScreenInfo.screenFrame
        let width = Constants.Window.expandedWidth
        let height = Constants.Window.expandedHeight

        let x = (screen.width - width) / 2 + screen.origin.x
        let y = screen.maxY - ScreenInfo.menuBarHeight - height + (ScreenInfo.hasNotch ? 4 : 0)

        return NSRect(x: x, y: y, width: width, height: height)
    }

    /// Recalculate position (call when screen parameters change).
    static func repositionWindow(_ window: NSWindow, expanded: Bool) {
        let frame = expanded ? expandedFrame() : collapsedFrame()
        window.setFrame(frame, display: true, animate: true)
    }
}
