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
        let notchWidth = ScreenInfo.notchWidth()
        let cornerRadius = Constants.Window.notchCornerRadius

        let totalWidth = rect.width
        let totalHeight = rect.height

        let collapsedHeight = ScreenInfo.notchHeight() + Constants.Window.notchCollapsedExtension
        let currentHeight = collapsedHeight + (totalHeight - collapsedHeight) * expansion

        let neckWidth = notchWidth + Constants.Window.notchCollapsedPadding * 2
        let currentWidth = neckWidth + (totalWidth - neckWidth) * expansion
        let left = (totalWidth - currentWidth) / 2
        let right = left + currentWidth

        let topCRCollapsed = Constants.Window.notchTopCornerRadiusCollapsed
        let topCRExpanded = Constants.Window.notchTopCornerRadiusExpanded
        let topCR = min(topCRCollapsed + (topCRExpanded - topCRCollapsed) * expansion,
                        currentWidth / 2, currentHeight / 2)

        // Body is narrower than the full width — ears extend to full width at top
        let bodyLeft = left + topCR
        let bodyRight = right - topCR
        let bodyWidth = bodyRight - bodyLeft
        let cr = min(cornerRadius, bodyWidth / 2, currentHeight / 2)

        var path = Path()

        // Start at body left side, below the left ear
        path.move(to: CGPoint(x: bodyLeft, y: topCR))

        // Left ear: concave fillet — arc center at (left, topCR), scoops inward
        path.addArc(
            center: CGPoint(x: left, y: topCR),
            radius: topCR,
            startAngle: .degrees(0),
            endAngle: .degrees(270),
            clockwise: true
        )

        // Top edge (full width including ears)
        path.addLine(to: CGPoint(x: right, y: 0))

        // Right ear: concave fillet — arc center at (right, topCR), scoops inward
        path.addArc(
            center: CGPoint(x: right, y: topCR),
            radius: topCR,
            startAngle: .degrees(270),
            endAngle: .degrees(180),
            clockwise: true
        )

        // Right side down to bottom-right arc
        path.addLine(to: CGPoint(x: bodyRight, y: currentHeight - cr))

        // Bottom-right corner
        path.addArc(
            center: CGPoint(x: bodyRight - cr, y: currentHeight - cr),
            radius: cr,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )

        // Bottom edge
        path.addLine(to: CGPoint(x: bodyLeft + cr, y: currentHeight))

        // Bottom-left corner
        path.addArc(
            center: CGPoint(x: bodyLeft + cr, y: currentHeight - cr),
            radius: cr,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )

        // Left side back up
        path.addLine(to: CGPoint(x: bodyLeft, y: topCR))

        path.closeSubpath()
        return path
    }
}
