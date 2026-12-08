import SwiftUI

/// A shape for non-notch screens that hangs from the screen's top edge.
///
/// Uses the same concave-shoulder geometry as ``NotchShape``: the top edge
/// spans the full width (flush with screen top), concave fillets sweep
/// inward to a narrower body, and convex rounded corners finish the bottom.
/// Width animates from collapsed to expanded via `expansion` (0...1).
struct TabShape: Shape {
    /// 0 = collapsed (narrow tab), 1 = fully expanded
    var expansion: CGFloat

    var animatableData: CGFloat {
        get { expansion }
        set { expansion = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let totalWidth = rect.width
        let totalHeight = rect.height

        let collapsedWidth = Constants.Window.tabCollapsedWidth
        let currentWidth = collapsedWidth + (totalWidth - collapsedWidth) * expansion

        let collapsedHeight = Constants.Window.tabCollapsedHeight
        let currentHeight = collapsedHeight + (totalHeight - collapsedHeight) * expansion

        let left = (totalWidth - currentWidth) / 2
        let right = left + currentWidth

        let topCRCollapsed = Constants.Window.tabTopCornerRadiusCollapsed
        let topCRExpanded = Constants.Window.tabTopCornerRadiusExpanded
        let topCR = min(
            topCRCollapsed + (topCRExpanded - topCRCollapsed) * expansion,
            currentWidth / 2, currentHeight / 2
        )

        let bodyLeft = left + topCR
        let bodyRight = right - topCR
        let bodyWidth = bodyRight - bodyLeft
        let cr = min(Constants.Window.tabBottomCornerRadius,
                     bodyWidth / 2, currentHeight / 2)

        var path = Path()

        // Start at body left side, below the left shoulder
        path.move(to: CGPoint(x: bodyLeft, y: topCR))

        // Left shoulder: concave fillet — arc center at outer corner (left, topCR)
        path.addArc(
            center: CGPoint(x: left, y: topCR),
            radius: topCR,
            startAngle: .degrees(0),
            endAngle: .degrees(270),
            clockwise: true
        )

        // Top edge (full width including wings)
        path.addLine(to: CGPoint(x: right, y: 0))

        // Right shoulder: concave fillet — arc center at outer corner (right, topCR)
        path.addArc(
            center: CGPoint(x: right, y: topCR),
            radius: topCR,
            startAngle: .degrees(270),
            endAngle: .degrees(180),
            clockwise: true
        )

        // Right body side down to bottom-right corner
        path.addLine(to: CGPoint(x: bodyRight, y: currentHeight - cr))

        // Bottom-right corner (convex)
        path.addArc(
            center: CGPoint(x: bodyRight - cr, y: currentHeight - cr),
            radius: cr,
            startAngle: .degrees(0),
            endAngle: .degrees(90),
            clockwise: false
        )

        // Bottom edge
        path.addLine(to: CGPoint(x: bodyLeft + cr, y: currentHeight))

        // Bottom-left corner (convex)
        path.addArc(
            center: CGPoint(x: bodyLeft + cr, y: currentHeight - cr),
            radius: cr,
            startAngle: .degrees(90),
            endAngle: .degrees(180),
            clockwise: false
        )

        // Left body side back up to start
        path.addLine(to: CGPoint(x: bodyLeft, y: topCR))

        path.closeSubpath()
        return path
    }
}
