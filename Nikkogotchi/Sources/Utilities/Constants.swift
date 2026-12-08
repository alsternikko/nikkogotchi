import Foundation
import AppKit
import SwiftUI

/// Central constants for the Nikkogotchi app
enum Constants {
    // MARK: - Window Dimensions

    enum Window {
        // MARK: Notch-integrated dimensions (used when a physical notch is present)

        /// Extra width beyond the notch on each side in collapsed state
        static let notchCollapsedPadding: CGFloat = 20
        /// How far the visible area extends below the notch in collapsed state
        static let notchCollapsedExtension: CGFloat = 30
        /// Target width for the expanded panel
        static let notchExpandedWidth: CGFloat = 360
        /// How far the visible area extends below the notch in expanded state
        static let notchExpandedExtension: CGFloat = 260

        /// Corner radius for the visible bottom portion of the notch shape
        static let notchCornerRadius: CGFloat = 18
        /// Top corner radius in collapsed state (subtle)
        static let notchTopCornerRadiusCollapsed: CGFloat = 6
        /// Top corner radius in expanded state (prominent)
        static let notchTopCornerRadiusExpanded: CGFloat = 16

        // MARK: Tab dimensions (non-notch screens, top-aligned)

        static let tabCollapsedWidth: CGFloat = 220
        static let tabCollapsedHeight: CGFloat = 30
        static let tabExpandedWidth: CGFloat = 360
        static let tabExpandedHeight: CGFloat = 260

        /// Concave shoulder fillet radius in collapsed state (small wings)
        static let tabTopCornerRadiusCollapsed: CGFloat = 6
        /// Concave shoulder fillet radius in expanded state (prominent wings)
        static let tabTopCornerRadiusExpanded: CGFloat = 16
        /// Convex bottom corner radius
        static let tabBottomCornerRadius: CGFloat = 18

        // MARK: Animation

        static let animationResponse: Double = 0.30
        static let animationDamping: Double = 0.75
    }

    // MARK: - Pet Lifecycle Timing

    enum Lifecycle {
        /// Duration of each growth stage (in seconds)
        static let eggDuration: TimeInterval = 180         // 3 minutes
        static let babyDuration: TimeInterval = 1200        // 20 minutes
        static let childDuration: TimeInterval = 7200       // 2 hours
        static let teenDuration: TimeInterval = 14400       // 4 hours

        /// Stat decay intervals per growth stage (seconds per heart lost)
        static let babyHungerDecay: TimeInterval = 180      // 3 minutes
        static let babyHappinessDecay: TimeInterval = 240   // 4 minutes

        static let childHungerDecay: TimeInterval = 1800    // 30 minutes
        static let childHappinessDecay: TimeInterval = 2400 // 40 minutes

        static let teenHungerDecay: TimeInterval = 2700     // 45 minutes
        static let teenHappinessDecay: TimeInterval = 3000  // 50 minutes

        static let adultHungerDecay: TimeInterval = 3600    // 60 minutes
        static let adultHappinessDecay: TimeInterval = 4500 // 75 minutes

        /// Tick interval for the lifecycle timer
        static let tickInterval: TimeInterval = 30

        /// Max offline grace period before retroactive decay caps
        static let maxOfflineGrace: TimeInterval = 86400    // 24 hours

        /// Max care mistakes before death
        static let maxCareMistakes: Int = 5
    }

    // MARK: - ASCII Animation Timing

    enum Animation {
        static let idleFrameInterval: TimeInterval = 0.5
        static let eatingFrameInterval: TimeInterval = 0.2
        static let sleepingFrameInterval: TimeInterval = 1.0
        static let happyFrameInterval: TimeInterval = 0.3
    }

    // MARK: - Colors

    enum Colors {
        static let background = NSColor.black
        static let happyText = NSColor.systemGreen
        static let contentText = NSColor.white
        static let hungryText = NSColor.systemOrange
        static let sadText = NSColor.systemYellow
        static let sickText = NSColor.systemRed
        static let deadText = NSColor.systemGray
        static let sleepingText = NSColor.systemBlue
    }

    // MARK: - Fonts

    enum Fonts {
        private static let familyName = "Google Sans Code"

        static func code(size: CGFloat, weight: Font.Weight = .regular) -> Font {
            Font.custom(familyName, size: size).weight(weight)
        }

        static let asciiSmall: CGFloat = 8
        static let asciiLarge: CGFloat = 12
        static let statsFont: CGFloat = 10
        static let buttonFont: CGFloat = 11
        static let labelFont: CGFloat = 9
        static let tinyFont: CGFloat = 7
    }
}
