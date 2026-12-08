import SwiftUI

/// The expanded Dynamic Island view showing the pet, stats, and action buttons.
struct ExpandedView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        VStack(spacing: 12) {
            PetView(petStore: petStore, compact: false)
                .frame(maxHeight: 100)

            if petStore.petState.isAlive && petStore.petState.growthStage != .egg {
                StatsView(petState: petStore.petState)
            }

            Text("> \(stageLabel)")
                .font(Constants.Fonts.code(size: Constants.Fonts.labelFont))
                .foregroundColor(.white.opacity(0.5))

            ButtonBarView(petStore: petStore)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var stageLabel: String {
        let stage = petStore.petState.growthStage.rawValue.capitalized
        let species = petStore.petState.species.displayName
        if !petStore.petState.isAlive {
            return "\(species) // R.I.P."
        }
        return "\(species) // \(stage)"
    }
}

/// Displays hunger, happiness, and health as ASCII stat bars.
struct StatsView: View {
    let petState: PetState

    var body: some View {
        HStack(spacing: 16) {
            statBar(label: "HUN", value: petState.hunger, color: .orange)
            statBar(label: "HAP", value: petState.happiness, color: .green)
            statBar(label: "HP", value: petState.health, color: .red)
        }
    }

    private func statBar(label: String, value: Int, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(Constants.Fonts.code(size: Constants.Fonts.tinyFont))
                .foregroundColor(.white.opacity(0.5))
            HStack(spacing: 1) {
                ForEach(0..<4, id: \.self) { i in
                    Text(i < value ? "\u{2588}" : "\u{2591}")
                        .font(Constants.Fonts.code(size: Constants.Fonts.statsFont))
                        .foregroundColor(i < value ? color : .gray.opacity(0.3))
                }
            }
        }
    }
}
