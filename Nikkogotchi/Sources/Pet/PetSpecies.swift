import Foundation

/// Available pet species the player can choose from.
enum PetSpecies: String, Codable, CaseIterable, Identifiable {
    case bunny
    case cat

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bunny: return "Bunny"
        case .cat: return "Cat"
        }
    }

    var emoji: String {
        switch self {
        case .bunny: return "🐰"
        case .cat: return "🐱"
        }
    }
}
