import Foundation

/// Food categories with different nutritional effects on the pet.
enum FoodType: String, Codable {
    // V2 basic foods (from button interactions)
    case meal       // Standard meal
    case snack      // Quick snack

    // V1 file-based foods (for drag-and-drop feeding)
    case berry      // Images
    case feast      // Videos
    case brainFood  // Code files
    case bread      // Documents
    case mysteryBox // Archives
    case junkFood   // Executables
    case treat      // Audio

    var displayName: String {
        switch self {
        case .meal: return "Meal"
        case .snack: return "Snack"
        case .berry: return "Berry"
        case .feast: return "Feast"
        case .brainFood: return "Brain Food"
        case .bread: return "Bread"
        case .mysteryBox: return "Mystery Box"
        case .junkFood: return "Junk Food"
        case .treat: return "Treat"
        }
    }

    var emoji: String {
        switch self {
        case .meal: return "🍖"
        case .snack: return "🍪"
        case .berry: return "🫐"
        case .feast: return "🍗"
        case .brainFood: return "🧠"
        case .bread: return "🍞"
        case .mysteryBox: return "📦"
        case .junkFood: return "🍔"
        case .treat: return "🍬"
        }
    }

    /// How many hunger hearts this food restores (0-4).
    var hungerRestore: Int {
        switch self {
        case .meal: return 2
        case .snack: return 1
        case .berry, .treat: return 2
        case .feast: return 3
        case .brainFood: return 3
        case .bread: return 1
        case .mysteryBox: return Int.random(in: 1...3)
        case .junkFood: return 1
        }
    }

    /// How many happiness hearts this food restores.
    var happinessRestore: Int {
        switch self {
        case .meal: return 0
        case .snack: return 1
        case .berry, .treat: return 1
        case .feast: return 2
        case .brainFood: return 2
        case .bread: return 0
        case .mysteryBox: return Int.random(in: 0...2)
        case .junkFood: return 1
        }
    }

    /// Health effect (-1 to +2).
    var healthEffect: Int {
        switch self {
        case .meal: return 0
        case .snack: return 0
        case .berry, .treat: return 1
        case .feast: return 1
        case .brainFood: return 1
        case .bread: return 0
        case .mysteryBox: return Int.random(in: -1...1)
        case .junkFood: return -1
        }
    }
}
