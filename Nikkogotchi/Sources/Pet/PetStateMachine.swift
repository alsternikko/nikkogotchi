import Foundation

/// Events that drive pet state transitions.
enum PetEvent {
    case timeTick(elapsed: TimeInterval)
    case fed(FoodType)
    case played
    case petted
    case slept
    case wokeUp
    case gaveMedicine
    case neglected
    case reset(PetSpecies)
}

/// Pure state machine: given current state and an event, produces the next state.
enum PetStateMachine {
    static func transition(state: PetState, event: PetEvent) -> PetState {
        guard state.isAlive || isResetEvent(event) else { return state }

        var next = state

        switch event {
        case .timeTick(let elapsed):
            next = handleTimeTick(state: next, elapsed: elapsed)

        case .fed(let food):
            next = handleFeeding(state: next, food: food)

        case .played:
            next = handlePlay(state: next)

        case .petted:
            next.happiness = min(4, next.happiness + 1)
            next.mood = next.happiness >= 3 ? .happy : .content

        case .slept:
            next.mood = .sleeping

        case .wokeUp:
            next.mood = deriveMood(from: next)
            next.happiness = min(4, next.happiness + 1)

        case .gaveMedicine:
            if next.mood == .sick {
                next.health = min(4, next.health + 2)
                next.mood = deriveMood(from: next)
            }

        case .neglected:
            next.careMistakes += 1
            if next.careMistakes >= Constants.Lifecycle.maxCareMistakes {
                next.health = 0
                next.mood = .dead
                next.isAlive = false
            }

        case .reset(let species):
            next = PetState.newPet(species: species)
        }

        // Check for death
        if next.health <= 0 && next.isAlive {
            next.mood = .dead
            next.isAlive = false
        }

        return next
    }

    // MARK: - Time Tick

    private static func handleTimeTick(state: PetState, elapsed: TimeInterval) -> PetState {
        var next = state

        // Don't tick while sleeping or in egg
        if next.mood == .sleeping { return next }

        next.ageInSeconds += elapsed

        // Check growth stage evolution
        if let duration = next.growthStage.duration {
            let timeInStage = Date().timeIntervalSince(next.stageStartTime)
            if timeInStage >= duration, let nextStage = next.growthStage.next {
                next.growthStage = nextStage
                next.stageStartTime = Date()
                if nextStage == .baby {
                    next.mood = .content
                }
            }
        }

        // Decay hunger
        let hungerInterval = next.growthStage.hungerDecayInterval
        if hungerInterval < .infinity {
            let timeSinceHungerDecay = Date().timeIntervalSince(next.lastHungerDecay)
            if timeSinceHungerDecay >= hungerInterval {
                next.hunger = max(0, next.hunger - 1)
                next.lastHungerDecay = Date()
            }
        }

        // Decay happiness
        let happinessInterval = next.growthStage.happinessDecayInterval
        if happinessInterval < .infinity {
            let timeSinceHappinessDecay = Date().timeIntervalSince(next.lastHappinessDecay)
            if timeSinceHappinessDecay >= happinessInterval {
                next.happiness = max(0, next.happiness - 1)
                next.lastHappinessDecay = Date()
            }
        }

        // Health decay when starving
        if next.hunger == 0 {
            next.health = max(0, next.health - 1)
            if next.mood != .sick {
                next.mood = .sick
            }
        }

        // Update mood based on stats
        if next.health > 0 && next.mood != .sleeping {
            next.mood = deriveMood(from: next)
        }

        return next
    }

    // MARK: - Feeding

    private static func handleFeeding(state: PetState, food: FoodType) -> PetState {
        var next = state
        guard next.growthStage != .egg else { return next }
        guard next.mood != .sleeping else { return next }

        next.mood = .eating
        next.hunger = min(4, next.hunger + food.hungerRestore)
        next.happiness = min(4, next.happiness + food.happinessRestore)
        next.health = min(4, max(0, next.health + food.healthEffect))
        next.lastHungerDecay = Date() // Reset decay timer after feeding

        return next
    }

    // MARK: - Play

    private static func handlePlay(state: PetState) -> PetState {
        var next = state
        guard next.growthStage >= .baby else { return next }
        guard next.mood != .sleeping else { return next }

        next.mood = .playing
        next.happiness = min(4, next.happiness + 2)
        next.hunger = max(0, next.hunger - 1) // Playing makes you hungry

        return next
    }

    // MARK: - Helpers

    private static func deriveMood(from state: PetState) -> PetMood {
        if state.health <= 1 { return .sick }
        if state.hunger == 0 { return .hungry }
        if state.happiness == 0 { return .sad }
        if state.happiness >= 3 { return .happy }
        return .content
    }

    private static func isResetEvent(_ event: PetEvent) -> Bool {
        if case .reset = event { return true }
        return false
    }
}
