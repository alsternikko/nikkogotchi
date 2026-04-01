import AppKit
import SwiftUI

/// Manages the expand/collapse animation of the notch window (Dynamic Island behavior).
final class DynamicIslandAnimator: ObservableObject {
    @Published var isExpanded: Bool = false

    private weak var window: NSWindow?

    init(window: NSWindow? = nil) {
        self.window = window
    }

    func setWindow(_ window: NSWindow) {
        self.window = window
    }

    /// Expand the window with a spring-like animation.
    func expand() {
        guard !isExpanded else { return }
        isExpanded = true

        NSAnimationContext.runAnimationGroup { context in
            context.duration = Constants.Window.animationResponse
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 1.0, 0.4, 1.0)
            context.allowsImplicitAnimation = true
            window?.animator().setFrame(NotchPositioning.expandedFrame(), display: true)
        }
    }

    /// Collapse the window back to notch/pill shape.
    func collapse() {
        guard isExpanded else { return }
        isExpanded = false

        NSAnimationContext.runAnimationGroup { context in
            context.duration = Constants.Window.animationResponse
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 0.2, 1.0)
            context.allowsImplicitAnimation = true
            window?.animator().setFrame(NotchPositioning.collapsedFrame(), display: true)
        }
    }

    /// Toggle between expanded and collapsed.
    func toggle() {
        if isExpanded {
            collapse()
        } else {
            expand()
        }
    }
}
