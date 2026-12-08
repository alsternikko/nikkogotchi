import SwiftUI

/// Three context-sensitive action buttons styled as terminal commands.
struct ButtonBarView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        let actions = PetActionContext.actions(for: petStore.petState)

        HStack(spacing: 12) {
            ForEach(actions) { action in
                Button(action: {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.6)) {
                        petStore.processEvent(action.event)
                    }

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
                    Text("[\(action.label.uppercased())]")
                        .font(Constants.Fonts.code(size: Constants.Fonts.labelFont, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .frame(width: 64, height: 32)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}
