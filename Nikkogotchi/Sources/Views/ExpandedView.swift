import SwiftUI

/// The expanded Dynamic Island view showing the pet, stats, and action buttons.
struct ExpandedView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        VStack(spacing: 12) {
            // Pet ASCII art
            PetView(petStore: petStore, compact: false)
                .frame(maxHeight: 100)

            // Stat bars
            if petStore.petState.isAlive && petStore.petState.growthStage != .egg {
                StatsView(petState: petStore.petState)
            }

            // Growth stage label
            Text(stageLabel)
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))

            // Action buttons
            ButtonBarView(petStore: petStore)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var stageLabel: String {
        let stage = petStore.petState.growthStage.rawValue.capitalized
        let species = petStore.petState.species.displayName
        if !petStore.petState.isAlive {
            return "\(species) · R.I.P."
        }
        return "\(species) · \(stage)"
    }
}

/// Displays hunger, happiness, and health as heart-based stat bars.
struct StatsView: View {
    let petState: PetState

    var body: some View {
        HStack(spacing: 20) {
            statBar(label: "HUN", value: petState.hunger, color: .orange)
            statBar(label: "HAP", value: petState.happiness, color: .green)
            statBar(label: "HP", value: petState.health, color: .red)
        }
    }

    private func statBar(label: String, value: Int, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 7, design: .monospaced))
                .foregroundColor(.white.opacity(0.5))
            HStack(spacing: 2) {
                ForEach(0..<4, id: \.self) { i in
                    Text(i < value ? "♥" : "♡")
                        .font(.system(size: 9))
                        .foregroundColor(i < value ? color : .gray.opacity(0.4))
                }
            }
        }
    }
}
