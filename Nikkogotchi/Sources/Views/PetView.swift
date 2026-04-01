import SwiftUI
import Combine

/// Renders the animated ASCII pet character.
struct PetView: View {
    @ObservedObject var petStore: PetStore
    @StateObject private var animator = ASCIIAnimator()
    let compact: Bool

    var body: some View {
        ASCIIRenderer.render(
            frame: animator.currentFrame,
            mood: petStore.petState.mood,
            fontSize: compact ? Constants.Fonts.asciiSmall : Constants.Fonts.asciiLarge
        )
        .onChange(of: petStore.petState.mood) { _, newMood in
            updateAnimation(mood: newMood)
        }
        .onChange(of: petStore.petState.species) { _, _ in
            updateAnimation(mood: petStore.petState.mood)
        }
        .onAppear {
            updateAnimation(mood: petStore.petState.mood)
        }
    }

    private func updateAnimation(mood: PetMood) {
        let frames = ASCIIArtLibrary.frames(
            species: petStore.petState.species,
            mood: mood,
            compact: compact
        )
        let interval = ASCIIAnimator.interval(for: mood)
        animator.setFrames(frames, interval: interval)
    }
}
