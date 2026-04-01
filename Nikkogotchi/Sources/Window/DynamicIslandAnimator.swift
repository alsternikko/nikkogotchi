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

    private var swiftUISpring: Animation {
        .spring(response: Constants.Window.animationResponse,
                dampingFraction: Constants.Window.animationDamping)
    }

    /// Expand the window with a spring-like animation.
    func expand() {
        guard !isExpanded else { return }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = Constants.Window.animationResponse
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.2, 1.0, 0.4, 1.0)
            context.allowsImplicitAnimation = true
            window?.animator().setFrame(NotchPositioning.expandedFrame(), display: true)
        }

        withAnimation(swiftUISpring) {
            isExpanded = true
        }
    }

    /// Collapse the window back to notch/pill shape.
    func collapse() {
        guard isExpanded else { return }

        NSAnimationContext.runAnimationGroup { context in
            context.duration = Constants.Window.animationResponse
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.4, 0.0, 0.2, 1.0)
            context.allowsImplicitAnimation = true
            window?.animator().setFrame(NotchPositioning.collapsedFrame(), display: true)
        }

        withAnimation(swiftUISpring) {
            isExpanded = false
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
