import SwiftUI

/// Root SwiftUI view hosted inside the NotchWindow.
/// Switches between collapsed (pill) and expanded (Dynamic Island) views.
struct NotchView: View {
    @ObservedObject var petStore: PetStore
    @ObservedObject var animator: DynamicIslandAnimator

    var body: some View {
        ZStack {
            // Black background with rounded corners
            RoundedRectangle(
                cornerRadius: animator.isExpanded
                    ? Constants.Window.expandedCornerRadius
                    : Constants.Window.collapsedCornerRadius
            )
            .fill(Color.black)
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)

            // Content
            if !petStore.hasChosenPet {
                if animator.isExpanded {
                    PetSelectionView(petStore: petStore)
                } else {
                    // Collapsed: show a hint to hover
                    Text("🥚")
                        .font(.system(size: 16))
                }
            } else if animator.isExpanded {
                ExpandedView(petStore: petStore)
            } else {
                // Collapsed: show compact ASCII pet
                CollapsedView(petStore: petStore)
            }
        }
        .frame(
            maxWidth: .infinity,
            maxHeight: .infinity
        )
        .onTapGesture {
            animator.toggle()
        }
    }
}

/// The collapsed pill view showing a tiny ASCII pet with stars.
struct CollapsedView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        HStack(spacing: 8) {
            // Stars/dots decoration (like the reference image)
            Text("·")
                .font(.system(size: 8, design: .monospaced))
                .foregroundColor(.white.opacity(0.3))

            PetView(petStore: petStore, compact: true)

            // Indicator dots for stats
            HStack(spacing: 3) {
                Circle()
                    .fill(hungerColor)
                    .frame(width: 4, height: 4)
                Circle()
                    .fill(happinessColor)
                    .frame(width: 4, height: 4)
                Circle()
                    .fill(healthColor)
                    .frame(width: 4, height: 4)
            }
        }
        .padding(.horizontal, 12)
    }

    private var hungerColor: Color {
        petStore.petState.hunger >= 2 ? .green : (petStore.petState.hunger >= 1 ? .orange : .red)
    }

    private var happinessColor: Color {
        petStore.petState.happiness >= 2 ? .green : (petStore.petState.happiness >= 1 ? .orange : .red)
    }

    private var healthColor: Color {
        petStore.petState.health >= 2 ? .green : (petStore.petState.health >= 1 ? .orange : .red)
    }
}
