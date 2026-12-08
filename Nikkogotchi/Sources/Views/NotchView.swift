import SwiftUI

/// Root SwiftUI view hosted inside the NotchWindow.
/// On notch screens the background uses NotchShape to blend with the hardware notch.
/// On non-notch screens it uses TabShape — a top-aligned tab with a flat top edge.
struct NotchView: View {
    @ObservedObject var petStore: PetStore
    @ObservedObject var animator: DynamicIslandAnimator

    private var useNotchShape: Bool { animator.screenHasNotch }

    private var expansion: CGFloat { animator.isExpanded ? 1 : 0 }

    var body: some View {
        ZStack {
            background
            nightSky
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
        if useNotchShape {
            return animator.isExpanded ? 8 : ScreenInfo.notchHeight()
        }
        return animator.isExpanded ? 8 : 4
    }

    // MARK: - Background

    @ViewBuilder
    private var background: some View {
        if useNotchShape {
            NotchShape(expansion: expansion)
                .fill(Color.black)
        } else {
            TabShape(expansion: expansion)
                .fill(Color.black)
                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
        }
    }

    // MARK: - Night Sky

    @ViewBuilder
    private var nightSky: some View {
        if useNotchShape {
            NightSkyView()
                .clipShape(NotchShape(expansion: expansion))
                .allowsHitTesting(false)
        } else {
            NightSkyView()
                .clipShape(TabShape(expansion: expansion))
                .allowsHitTesting(false)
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
                Text("_")
                    .font(Constants.Fonts.code(size: 14))
                    .foregroundColor(.white.opacity(0.6))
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

/// The collapsed pill view showing a tiny ASCII pet with terminal-style indicators.
struct CollapsedView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        HStack(spacing: 6) {
            Text(">")
                .font(Constants.Fonts.code(size: Constants.Fonts.asciiSmall))
                .foregroundColor(.white.opacity(0.3))

            PetView(petStore: petStore, compact: true)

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
