import SwiftUI

/// Converts ASCII art frames into styled attributed strings for SwiftUI rendering.
enum ASCIIRenderer {
    static func render(frame: String, mood: PetMood, fontSize: CGFloat) -> some View {
        Text(frame)
            .font(Constants.Fonts.code(size: fontSize))
            .foregroundColor(color(for: mood))
            .multilineTextAlignment(.center)
            .lineSpacing(2)
    }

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
