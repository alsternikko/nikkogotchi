import AppKit
import SwiftUI

/// Manages the notch overlay window and hosts the SwiftUI content.
final class NotchWindowController: NSWindowController {
    private let petStore: PetStore
    private let animator = DynamicIslandAnimator()
    private var trackingArea: NSTrackingArea?
    private var screenChangeObserver: Any?
    private var collapseTimer: DispatchWorkItem?

    init(petStore: PetStore) {
        self.petStore = petStore

        let notchWindow = NotchWindow(contentRect: NotchPositioning.collapsedFrame())
        super.init(window: notchWindow)

        animator.setWindow(notchWindow)
        setupContentView()
        setupHoverTracking()
        observeScreenChanges()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        if let observer = screenChangeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    // MARK: - Setup

    private func setupContentView() {
        guard let window = window else { return }

        let rootView = NotchView(petStore: petStore, animator: animator)
        let hostingView = NSHostingView(rootView: rootView)
        hostingView.frame = window.contentView?.bounds ?? .zero
        hostingView.autoresizingMask = [.width, .height]

        window.contentView = hostingView
    }

    private func setupHoverTracking() {
        guard let contentView = window?.contentView else { return }

        let area = NSTrackingArea(
            rect: contentView.bounds,
            options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
            owner: self,
            userInfo: nil
        )
        contentView.addTrackingArea(area)
        trackingArea = area
    }

    private func observeScreenChanges() {
        screenChangeObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreenChange()
        }
    }

    // MARK: - Hover Events

    override func mouseEntered(with event: NSEvent) {
        collapseTimer?.cancel()
        collapseTimer = nil
        animator.expand()
    }

    override func mouseExited(with event: NSEvent) {
        collapseTimer?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.animator.collapse()
        }
        collapseTimer = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: work)
    }

    // MARK: - Screen Management

    /// Called by AppDelegate when the user picks a different display.
    func moveToPreferredScreen() {
        animator.resetForScreenChange()
    }

    /// Re-resolve the preferred screen after a display connect/disconnect.
    private func handleScreenChange() {
        animator.resetForScreenChange()
    }

    override func showWindow(_ sender: Any?) {
        super.showWindow(sender)
        window?.orderFrontRegardless()
    }
}
