import SwiftUI

/// A shape that seamlessly extends the physical MacBook notch.
///
/// Width animates from notch-width (collapsed) to full window width (expanded),
/// creating the effect of the notch "opening up" to cover the menu bar area.
/// Top edge is always flat (hidden behind screen top / notch hardware).
/// Bottom edge has rounded corners.
struct NotchShape: Shape {
    /// 0 = collapsed (notch-width), 1 = fully expanded (full window width)
    var expansion: CGFloat

    var animatableData: CGFloat {
        get { expansion }
        set { expansion = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let notchWidth = ScreenInfo.notchWidth
        let cornerRadius = Constants.Window.notchCornerRadius

        let totalWidth = rect.width
        let totalHeight = rect.height

        let neckWidth = notchWidth + Constants.Window.notchCollapsedPadding * 2
        let currentWidth = neckWidth + (totalWidth - neckWidth) * expansion
        let left = (totalWidth - currentWidth) / 2
        let right = left + currentWidth
        let cr = min(cornerRadius, currentWidth / 2, totalHeight / 2)

        var path = Path()

        path.move(to: CGPoint(x: left, y: 0))

        // Top edge (hidden behind notch / screen top)
        path.addLine(to: CGPoint(x: right, y: 0))

        // Right side down to bottom-right arc
        path.addLine(to: CGPoint(x: right, y: totalHeight - cr))

        // Bottom-right corner
        path.addArc(
            center: CGPoint(x: right - cr, y: totalHeight - cr),
            radius: cr,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )

        // Bottom edge
        path.addLine(to: CGPoint(x: left + cr, y: totalHeight))

        // Bottom-left corner
        path.addArc(
            center: CGPoint(x: left + cr, y: totalHeight - cr),
            radius: cr,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )

        // Left side back up
        path.addLine(to: CGPoint(x: left, y: 0))

        path.closeSubpath()
        return path
    }
}
