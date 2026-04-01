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
        // Floating above normal windows
        level = .statusBar + 1

        // Transparent background
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false

        // Visible on all Spaces, stays during Mission Control
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]

        // Accept mouse events for hover and click
        ignoresMouseEvents = false
        acceptsMouseMovedEvents = true

        // Don't become key window (don't steal focus)
        isMovable = false
        isMovableByWindowBackground = false
    }

    // Allow the panel to become key only when clicked (for button interaction)
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}
