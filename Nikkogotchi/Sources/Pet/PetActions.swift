import Foundation

/// Defines the available actions for the three context-sensitive buttons.
struct PetAction: Identifiable {
    let id = UUID()
    let label: String
    let icon: String
    let event: PetEvent
}

/// Determines which actions are available based on current pet state.
enum PetActionContext {
    static func actions(for state: PetState) -> [PetAction] {
        if !state.isAlive {
            return [
                PetAction(label: "New Pet", icon: "🥚", event: .reset(state.species))
            ]
        }

        switch state.mood {
        case .sleeping:
            return [
                PetAction(label: "Wake Up", icon: "☀️", event: .wokeUp),
                PetAction(label: "Pet", icon: "❤️", event: .petted),
                PetAction(label: "Status", icon: "📊", event: .petted) // placeholder
            ]

        case .sick:
            return [
                PetAction(label: "Medicine", icon: "💊", event: .gaveMedicine),
                PetAction(label: "Feed", icon: "🍖", event: .fed(.meal)),
                PetAction(label: "Pet", icon: "❤️", event: .petted)
            ]

        case .hatching:
            return [] // No actions during egg stage

        default:
            return [
                PetAction(label: "Feed", icon: "🍖", event: .fed(.meal)),
                PetAction(label: "Play", icon: "🎮", event: .played),
                PetAction(label: "Sleep", icon: "💤", event: .slept)
            ]
        }
    }
}
