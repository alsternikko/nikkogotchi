import AppKit

/// A borderless, floating, transparent NSPanel that acts as the notch/Dynamic Island overlay.
final class NotchWindow: NSPanel {
    init(contentRect: NSRect) {
        super.init(
            contentRect: contentRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        configure()
    }

    private func configure() {
        // Render above the menu bar so the notch overlap region is on top
        level = .statusBar + 2

        isOpaque = false
        backgroundColor = .clear
        hasShadow = ScreenInfo.hasNotch

        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]

        ignoresMouseEvents = false
        acceptsMouseMovedEvents = true

        isMovable = false
        isMovableByWindowBackground = false
    }

    // Allow the panel to become key only when clicked (for button interaction)
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}
