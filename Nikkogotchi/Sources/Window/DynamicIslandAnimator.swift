import AppKit
import SwiftUI

/// Manages the expand/collapse state of the notch window (Dynamic Island behavior).
///
/// The window frame snaps instantly to the target size while SwiftUI handles
/// all visual animation via the animatable `NotchShape.expansion` property.
/// This avoids competing animation systems (AppKit vs SwiftUI) and keeps
/// the top edge permanently anchored to the screen top.
final class DynamicIslandAnimator: ObservableObject {
    @Published var isExpanded: Bool = false
    @Published var screenHasNotch: Bool = ScreenInfo.hasNotch()

    private weak var window: NSWindow?
    private var collapseFrameTimer: DispatchWorkItem?

    init(window: NSWindow? = nil) {
        self.window = window
    }

    func setWindow(_ window: NSWindow) {
        self.window = window
    }

    func expand() {
        guard !isExpanded else { return }

        collapseFrameTimer?.cancel()
        collapseFrameTimer = nil

        window?.setFrame(NotchPositioning.expandedFrame(), display: true)
        isExpanded = true
    }

    func collapse() {
        guard isExpanded else { return }

        isExpanded = false

        collapseFrameTimer?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.window?.setFrame(NotchPositioning.collapsedFrame(), display: true)
        }
        collapseFrameTimer = work
        let delay = Constants.Window.animationResponse + 0.05
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }

    func toggle() {
        if isExpanded { collapse() } else { expand() }
    }

    /// Snap to collapsed state on the current preferred screen.
    /// Updates `screenHasNotch` so SwiftUI picks the correct shape immediately.
    func resetForScreenChange() {
        collapseFrameTimer?.cancel()
        collapseFrameTimer = nil
        isExpanded = false
        screenHasNotch = ScreenInfo.hasNotch()
        window?.setFrame(NotchPositioning.collapsedFrame(), display: true)
    }
}
