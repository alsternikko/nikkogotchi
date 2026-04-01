import SwiftUI

/// A shape that seamlessly extends the physical MacBook notch.
///
/// The top portion matches the notch width (hidden behind the hardware).
/// In expanded state the sides curve outward below the notch into a wider panel.
/// On non-notch screens this is unused — the view falls back to RoundedRectangle.
struct NotchShape: Shape {
    /// 0 = collapsed (notch-width throughout), 1 = fully expanded (bottleneck widens)
    var expansion: CGFloat

    var animatableData: CGFloat {
        get { expansion }
        set { expansion = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let notchHeight = ScreenInfo.notchHeight
        let notchWidth = ScreenInfo.notchWidth
        let cornerRadius = Constants.Window.notchCornerRadius
        let bottleneckRadius = Constants.Window.notchBottleneckRadius

        let totalWidth = rect.width
        let totalHeight = rect.height

        // The top "neck" width matches the notch + collapsed padding
        let neckWidth = notchWidth + Constants.Window.notchCollapsedPadding * 2
        // The bottom body width interpolates between neck and total width
        let bodyWidth = neckWidth + (totalWidth - neckWidth) * expansion

        let neckLeft = (totalWidth - neckWidth) / 2
        let neckRight = neckLeft + neckWidth
        let bodyLeft = (totalWidth - bodyWidth) / 2
        let bodyRight = bodyLeft + bodyWidth

        // The vertical point where the neck ends and the curve begins
        let curveTop = notchHeight
        // How tall the transition curve is
        let curveHeight = bottleneckRadius * 2 * expansion
        let curveBottom = curveTop + curveHeight

        var path = Path()

        // Start at top-left of the neck
        path.move(to: CGPoint(x: neckLeft, y: 0))

        // Top edge (hidden behind notch)
        path.addLine(to: CGPoint(x: neckRight, y: 0))

        // Right side of the neck down to curve start
        path.addLine(to: CGPoint(x: neckRight, y: curveTop))

        // Right bezier curve: neck edge -> body edge
        if expansion > 0.001 {
            path.addCurve(
                to: CGPoint(x: bodyRight, y: curveBottom),
                control1: CGPoint(x: neckRight, y: curveTop + curveHeight * 0.6),
                control2: CGPoint(x: bodyRight, y: curveBottom - curveHeight * 0.4)
            )
        }

        // Right side down to bottom-right corner
        path.addLine(to: CGPoint(x: bodyRight, y: totalHeight - cornerRadius))

        // Bottom-right rounded corner
        path.addQuadCurve(
            to: CGPoint(x: bodyRight - cornerRadius, y: totalHeight),
            control: CGPoint(x: bodyRight, y: totalHeight)
        )

        // Bottom edge
        path.addLine(to: CGPoint(x: bodyLeft + cornerRadius, y: totalHeight))

        // Bottom-left rounded corner
        path.addQuadCurve(
            to: CGPoint(x: bodyLeft, y: totalHeight - cornerRadius),
            control: CGPoint(x: bodyLeft, y: totalHeight)
        )

        // Left side up to curve end
        path.addLine(to: CGPoint(x: bodyLeft, y: curveBottom))

        // Left bezier curve: body edge -> neck edge
        if expansion > 0.001 {
            path.addCurve(
                to: CGPoint(x: neckLeft, y: curveTop),
                control1: CGPoint(x: bodyLeft, y: curveBottom - curveHeight * 0.4),
                control2: CGPoint(x: neckLeft, y: curveTop + curveHeight * 0.6)
            )
        }

        // Left side back up to start
        path.addLine(to: CGPoint(x: neckLeft, y: 0))

        path.closeSubpath()
        return path
    }
}
