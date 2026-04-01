import SwiftUI

/// Converts ASCII art frames into styled attributed strings for SwiftUI rendering.
enum ASCIIRenderer {
    /// Create a styled Text view for the given ASCII frame and mood.
    static func render(frame: String, mood: PetMood, fontSize: CGFloat) -> some View {
        Text(frame)
            .font(.system(size: fontSize, design: .monospaced))
            .foregroundColor(color(for: mood))
            .multilineTextAlignment(.center)
            .lineSpacing(2)
    }

    /// Map mood to display color.
    static func color(for mood: PetMood) -> Color {
        switch mood {
        case .happy, .playing: return Color(.systemGreen)
        case .content, .hatching: return .white
        case .hungry: return Color(.systemOrange)
        case .sad: return Color(.systemYellow)
        case .eating: return .white
        case .sleeping: return Color(.systemBlue)
        case .sick: return Color(.systemRed)
        case .dead: return .gray
        }
    }
}
