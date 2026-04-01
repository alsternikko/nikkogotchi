import AppKit

/// Calculates the correct frame for the notch window based on screen geometry.
/// When a physical notch is present the window overlaps the notch area so only the
/// extension below (and beyond) the notch is visible — creating a seamless look.
enum NotchPositioning {

    // MARK: - Public

    static func collapsedFrame() -> NSRect {
        if let notch = ScreenInfo.notchRect {
            return notchCollapsedFrame(notch: notch)
        }
        return fallbackCollapsedFrame()
    }

    static func expandedFrame() -> NSRect {
        if let notch = ScreenInfo.notchRect {
            return notchExpandedFrame(notch: notch)
        }
        return fallbackExpandedFrame()
    }

    static func repositionWindow(_ window: NSWindow, expanded: Bool) {
        let frame = expanded ? expandedFrame() : collapsedFrame()
        window.setFrame(frame, display: true, animate: true)
    }

    // MARK: - Notch-integrated frames

    /// The window top aligns with the screen top (behind the notch hardware).
    /// Width = notch width + padding. Height = notch height + visible extension.
    private static func notchCollapsedFrame(notch: NSRect) -> NSRect {
        let screen = ScreenInfo.screenFrame
        let padding = Constants.Window.notchCollapsedPadding
        let ext = Constants.Window.notchCollapsedExtension

        let width = notch.width + padding * 2
        let height = ScreenInfo.notchHeight + ext
        let x = screen.origin.x + (screen.width - width) / 2
        let y = screen.maxY - height

        return NSRect(x: x, y: y, width: width, height: height)
    }

    /// Expanded: wider than the notch, extends further down. Top still at screen top.
    private static func notchExpandedFrame(notch: NSRect) -> NSRect {
        let screen = ScreenInfo.screenFrame
        let width = Constants.Window.notchExpandedWidth
        let ext = Constants.Window.notchExpandedExtension
        let height = ScreenInfo.notchHeight + ext
        let x = screen.origin.x + (screen.width - width) / 2
        let y = screen.maxY - height

        return NSRect(x: x, y: y, width: width, height: height)
    }

    // MARK: - Fallback (non-notch screens)

    private static func fallbackCollapsedFrame() -> NSRect {
        let screen = ScreenInfo.screenFrame
        let width = Constants.Window.collapsedWidth
        let height = Constants.Window.collapsedHeight
        let x = (screen.width - width) / 2 + screen.origin.x
        let y = screen.maxY - ScreenInfo.menuBarHeight - height
        return NSRect(x: x, y: y, width: width, height: height)
    }

    private static func fallbackExpandedFrame() -> NSRect {
        let screen = ScreenInfo.screenFrame
        let width = Constants.Window.expandedWidth
        let height = Constants.Window.expandedHeight
        let x = (screen.width - width) / 2 + screen.origin.x
        let y = screen.maxY - ScreenInfo.menuBarHeight - height
        return NSRect(x: x, y: y, width: width, height: height)
    }
}
