import SwiftUI

/// Three context-sensitive action buttons, inspired by the original Tamagotchi's A/B/C buttons.
struct ButtonBarView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        let actions = PetActionContext.actions(for: petStore.petState)

        HStack(spacing: 16) {
            ForEach(actions) { action in
                Button(action: {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                        petStore.processEvent(action.event)
                    }

                    // Reset transient moods after a delay
                    if case .eating = petStore.petState.mood {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            if petStore.petState.mood == .eating {
                                let derived = petStore.petState.hunger >= 3 ? PetMood.happy : .content
                                petStore.petState.mood = derived
                            }
                        }
                    }
                    if case .playing = petStore.petState.mood {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            if petStore.petState.mood == .playing {
                                petStore.petState.mood = .happy
                            }
                        }
                    }
                }) {
                    VStack(spacing: 4) {
                        Text(action.icon)
                            .font(.system(size: Constants.Fonts.buttonFont))
                        Text(action.label)
                            .font(.system(size: 8, design: .monospaced))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .frame(width: 60, height: 44)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(10)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
