import AppKit

/// Calculates the correct frame for the notch window based on screen geometry.
///
/// On notch screens the window overlaps the notch area so only the extension
/// below the notch is visible — creating a seamless look.
///
/// On non-notch screens the window is positioned flush with the screen's top
/// edge (above the menu bar) as a tab, visually consistent with the notch
/// variant.
enum NotchPositioning {

    // MARK: - Public

    static func collapsedFrame() -> NSRect {
        if let notch = ScreenInfo.notchRect() {
            return notchCollapsedFrame(notch: notch)
        }
        return tabCollapsedFrame()
    }

    static func expandedFrame() -> NSRect {
        if let notch = ScreenInfo.notchRect() {
            return notchExpandedFrame(notch: notch)
        }
        return tabExpandedFrame()
    }

    static func repositionWindow(_ window: NSWindow, expanded: Bool) {
        let frame = expanded ? expandedFrame() : collapsedFrame()
        window.setFrame(frame, display: true, animate: true)
    }

    // MARK: - Notch-integrated frames

    private static func notchCollapsedFrame(notch: NSRect) -> NSRect {
        let screen = ScreenInfo.screenFrame()
        let padding = Constants.Window.notchCollapsedPadding
        let ext = Constants.Window.notchCollapsedExtension

        let width = notch.width + padding * 2
        let height = ScreenInfo.notchHeight() + ext
        let x = screen.origin.x + (screen.width - width) / 2
        let y = screen.maxY - height

        return NSRect(x: x, y: y, width: width, height: height)
    }

    private static func notchExpandedFrame(notch: NSRect) -> NSRect {
        let screen = ScreenInfo.screenFrame()
        let width = Constants.Window.notchExpandedWidth
        let ext = Constants.Window.notchExpandedExtension
        let height = ScreenInfo.notchHeight() + ext
        let x = screen.origin.x + (screen.width - width) / 2
        let y = screen.maxY - height

        return NSRect(x: x, y: y, width: width, height: height)
    }

    // MARK: - Tab frames (non-notch screens, top-aligned)

    private static func tabCollapsedFrame() -> NSRect {
        let screen = ScreenInfo.screenFrame()
        let width = Constants.Window.tabCollapsedWidth
        let height = Constants.Window.tabCollapsedHeight
        let x = (screen.width - width) / 2 + screen.origin.x
        let y = screen.maxY - height
        return NSRect(x: x, y: y, width: width, height: height)
    }

    private static func tabExpandedFrame() -> NSRect {
        let screen = ScreenInfo.screenFrame()
        let width = Constants.Window.tabExpandedWidth
        let height = Constants.Window.tabExpandedHeight
        let x = (screen.width - width) / 2 + screen.origin.x
        let y = screen.maxY - height
        return NSRect(x: x, y: y, width: width, height: height)
    }
}
