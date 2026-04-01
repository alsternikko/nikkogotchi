import SwiftUI

/// Shown on first launch — lets the user choose their pet species.
struct PetSelectionView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        VStack(spacing: 16) {
            Text("Choose your pet")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.white)

            HStack(spacing: 24) {
                ForEach(PetSpecies.allCases) { species in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            petStore.choosePet(species: species)
                        }
                    }) {
                        VStack(spacing: 8) {
                            Text(previewArt(for: species))
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .lineSpacing(2)

                            Text(species.displayName)
                                .font(.system(size: 9, design: .monospaced))
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .frame(width: 110, height: 100)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func previewArt(for species: PetSpecies) -> String {
        switch species {
        case .bunny:
            return """
             (\\(\\
            ( o.o )
           o_(")(")
           """
        case .cat:
            return """
             /\\_/\\
            ( o.o )
             > ^ <
            """
        }
    }
}
