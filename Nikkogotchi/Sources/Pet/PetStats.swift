import Foundation

/// The growth stages of a pet's lifecycle.
enum PetGrowthStage: String, Codable, Comparable {
    case egg
    case baby
    case child
    case teen
    case adult

    private var order: Int {
        switch self {
        case .egg: return 0
        case .baby: return 1
        case .child: return 2
        case .teen: return 3
        case .adult: return 4
        }
    }

    static func < (lhs: PetGrowthStage, rhs: PetGrowthStage) -> Bool {
        lhs.order < rhs.order
    }

    /// Duration of this growth stage before evolving to the next.
    var duration: TimeInterval? {
        switch self {
        case .egg: return Constants.Lifecycle.eggDuration
        case .baby: return Constants.Lifecycle.babyDuration
        case .child: return Constants.Lifecycle.childDuration
        case .teen: return Constants.Lifecycle.teenDuration
        case .adult: return nil // permanent
        }
    }

    /// The next growth stage, if any.
    var next: PetGrowthStage? {
        switch self {
        case .egg: return .baby
        case .baby: return .child
        case .child: return .teen
        case .teen: return .adult
        case .adult: return nil
        }
    }

    /// Hunger decay interval (seconds per heart lost).
    var hungerDecayInterval: TimeInterval {
        switch self {
        case .egg: return .infinity
        case .baby: return Constants.Lifecycle.babyHungerDecay
        case .child: return Constants.Lifecycle.childHungerDecay
        case .teen: return Constants.Lifecycle.teenHungerDecay
        case .adult: return Constants.Lifecycle.adultHungerDecay
        }
    }

    /// Happiness decay interval (seconds per heart lost).
    var happinessDecayInterval: TimeInterval {
        switch self {
        case .egg: return .infinity
        case .baby: return Constants.Lifecycle.babyHappinessDecay
        case .child: return Constants.Lifecycle.childHappinessDecay
        case .teen: return Constants.Lifecycle.teenHappinessDecay
        case .adult: return Constants.Lifecycle.adultHappinessDecay
        }
    }
}

/// The emotional/activity state of the pet.
enum PetMood: String, Codable {
    case happy
    case content
    case hungry
    case sad
    case sleeping
    case eating
    case playing
    case sick
    case hatching
    case dead
}

/// The full state of a pet, including stats and metadata.
struct PetState: Codable {
    var species: PetSpecies
    var growthStage: PetGrowthStage
    var mood: PetMood

    /// Stats: 0-4 hearts each (matching original Tamagotchi)
    var hunger: Int          // 0 = starving, 4 = full
    var happiness: Int       // 0 = miserable, 4 = ecstatic
    var health: Int          // 0 = dead, 4 = perfect health

    /// Lifecycle tracking
    var ageInSeconds: TimeInterval
    var stageStartTime: Date
    var careMistakes: Int
    var isAlive: Bool

    /// Timestamps for decay calculation
    var lastHungerDecay: Date
    var lastHappinessDecay: Date
    var lastSaveTime: Date

    /// Create a new pet starting as an egg.
    static func newPet(species: PetSpecies) -> PetState {
        let now = Date()
        return PetState(
            species: species,
            growthStage: .egg,
            mood: .hatching,
            hunger: 4,
            happiness: 4,
            health: 4,
            ageInSeconds: 0,
            stageStartTime: now,
            careMistakes: 0,
            isAlive: true,
            lastHungerDecay: now,
            lastHappinessDecay: now,
            lastSaveTime: now
        )
    }
}
