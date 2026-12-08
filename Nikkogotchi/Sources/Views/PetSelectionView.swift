import SwiftUI

/// Shown on first launch -- lets the user choose their pet species.
struct PetSelectionView: View {
    @ObservedObject var petStore: PetStore

    var body: some View {
        VStack(spacing: 16) {
            Text("> select pet_species")
                .font(Constants.Fonts.code(size: Constants.Fonts.statsFont))
                .foregroundColor(.white)

            HStack(spacing: 20) {
                ForEach(PetSpecies.allCases) { species in
                    Button(action: {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            petStore.choosePet(species: species)
                        }
                    }) {
                        VStack(spacing: 6) {
                            Text(previewArt(for: species))
                                .font(Constants.Fonts.code(size: Constants.Fonts.statsFont))
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .lineSpacing(2)

                            Text(species.displayName.lowercased())
                                .font(Constants.Fonts.code(size: Constants.Fonts.labelFont))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .frame(width: 110, height: 100)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.white.opacity(0.15), lineWidth: 1)
                        )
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
