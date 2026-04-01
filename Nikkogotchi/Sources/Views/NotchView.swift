import SwiftUI

/// Root SwiftUI view hosted inside the NotchWindow.
/// On notch screens the background uses NotchShape to blend with the hardware notch.
/// On non-notch screens it falls back to a rounded pill / panel.
struct NotchView: View {
    @ObservedObject var petStore: PetStore
    @ObservedObject var animator: DynamicIslandAnimator

    private var useNotchShape: Bool { ScreenInfo.hasNotch }

    var body: some View {
        ZStack {
            background
            content
                .padding(.top, contentTopPadding)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.spring(response: Constants.Window.animationResponse,
                           dampingFraction: Constants.Window.animationDamping),
                   value: animator.isExpanded)
        .onTapGesture {
            animator.toggle()
        }
    }

    private var contentTopPadding: CGFloat {
        guard useNotchShape else { return 0 }
        // Collapsed: content sits below the physical notch
        // Expanded: small top margin (notch area is covered by the wide black shape)
        return animator.isExpanded ? 8 : ScreenInfo.notchHeight
    }

    // MARK: - Background

    @ViewBuilder
    private var background: some View {
        if useNotchShape {
            NotchShape(expansion: animator.isExpanded ? 1 : 0)
                .fill(Color.black)
        } else {
            RoundedRectangle(
                cornerRadius: animator.isExpanded
                    ? Constants.Window.expandedCornerRadius
                    : Constants.Window.collapsedCornerRadius
            )
            .fill(Color.black)
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if !petStore.hasChosenPet {
            if animator.isExpanded {
                PetSelectionView(petStore: petStore)
                    .transition(.opacity)
            } else {
                Text("🥚")
                    .font(.system(size: 16))
                    .transition(.opacity)
            }
        } else if animator.isExpanded {
            ExpandedView(petStore: petStore)
                .transition(.opacity)
        } else {
            CollapsedView(petStore: petStore)
                .transition(.opacity)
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
