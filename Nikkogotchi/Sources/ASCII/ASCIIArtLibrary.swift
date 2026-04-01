import Foundation

/// Library of all ASCII art frames organized by species and mood.
enum ASCIIArtLibrary {
    /// Get animation frames for a given species, mood, and whether it's collapsed or expanded view.
    static func frames(species: PetSpecies, mood: PetMood, compact: Bool = false) -> [String] {
        if compact {
            return compactFrames(species: species, mood: mood)
        }
        switch species {
        case .bunny: return bunnyFrames(mood: mood)
        case .cat: return catFrames(mood: mood)
        }
    }

    // MARK: - Compact Frames (for collapsed pill view, 2-3 lines)

    private static func compactFrames(species: PetSpecies, mood: PetMood) -> [String] {
        switch species {
        case .bunny:
            switch mood {
            case .hatching:
                return [
                    """
                     (\\(\\  z
                     ( -.-)
                    """,
                ]
            case .dead:
                return [
                    """
                     (\\(\\
                     ( x.x)
                    """,
                ]
            case .sleeping:
                return [
                    """
                     (\\(\\  z
                     ( -.-)
                    """,
                    """
                     (\\(\\  zZ
                     ( -.-)
                    """,
                ]
            default:
                return [
                    """
                     (\\(\\
                     ( o.o)
                    """,
                    """
                     (\\(\\
                     ( -._)
                    """,
                ]
            }

        case .cat:
            switch mood {
            case .dead:
                return [
                    """
                     /\\_/\\
                     (x.x )
                    """,
                ]
            case .sleeping:
                return [
                    """
                     /\\_/\\  z
                     (-.-)
                    """,
                    """
                     /\\_/\\ zZ
                     (-.-)
                    """,
                ]
            default:
                return [
                    """
                     /\\_/\\
                     (o.o )
                    """,
                    """
                     /\\_/\\
                     (-.- )
                    """,
                ]
            }
        }
    }

    // MARK: - Bunny Frames (expanded view)

    private static func bunnyFrames(mood: PetMood) -> [String] {
        switch mood {
        case .hatching:
            return [
                """
                    *  .  *
                  .  (\\(\\  .
                 *  ( -.-) z
                   o_(")(")
                    *  .  *
                """,
                """
                  .  *  .
                    (\\(\\ *
                 .  ( -.-)  z
                   o_(")(")
                  *  .  *  .
                """,
            ]

        case .happy:
            return [
                """
                   ★  ·  ★
                    (\\(\\
                   ( ^.^)
                   o_(")(")
                    ·  ★
                """,
                """
                  ·  ★  ·
                    (\\(\\
                   ( ^.^)/
                   o_(")(")
                   ★  ·  ★
                """,
                """
                   ★  ·
                     (\\(\\
                    ( ^.^)
                   o_(")(")
                  ·  ★  ·
                """,
            ]

        case .content:
            return [
                """
                    ·  .  ·
                     (\\(\\
                    ( o.o )
                   o_(")(")
                    ·     ·
                """,
                """
                   .  ·  .
                     (\\(\\
                    ( -._)
                   o_(")(")
                    .     .
                """,
            ]

        case .hungry:
            return [
                """
                     (\\(\\
                    ( >.< )
                   o_(")(")
                      ?
                """,
                """
                     (\\(\\
                    ( >o< )
                   o_(")(")
                     ?!
                """,
            ]

        case .sad:
            return [
                """
                     (\\(\\
                    ( ;_; )
                   o_(")(")
                      .
                """,
                """
                     (\\(\\
                    ( T.T )
                   o_(")(")
                     ..
                """,
            ]

        case .eating:
            return [
                """
                     (\\(\\
                    ( o.o) ~🍖
                   o_(")(")
                """,
                """
                     (\\(\\
                    ( -.-) 🍖
                   o_(")(")
                """,
                """
                     (\\(\\
                    ( ^.^)  ♪
                   o_(")(")
                """,
            ]

        case .playing:
            return [
                """
                  ♪  (\\(\\
                    ( ^o^)/
                   o_(")(")
                      ♫
                """,
                """
                     (\\(\\  ♫
                   \\( ^o^)
                   o_(")(")
                    ♪
                """,
                """
                  ♫  (\\(\\
                    ( ^.^)
                   o_(")(")  ♪
                """,
            ]

        case .sleeping:
            return [
                """
                     (\\(\\   z
                    ( -.-)
                   o_(")(")
                """,
                """
                     (\\(\\  zZ
                    ( -.-)
                   o_(")(")
                """,
                """
                     (\\(\\ zZz
                    ( -.-)
                   o_(")(")
                """,
            ]

        case .sick:
            return [
                """
                     (\\(\\
                    ( @.@)
                   o_(")(") ~
                      💧
                """,
                """
                     (\\(\\
                    ( @_@)
                   o_(")(")
                     💧
                """,
            ]

        case .dead:
            return [
                """
                     (\\(\\
                    ( x.x)
                   o_(")(")
                    R.I.P.
                """,
            ]
        }
    }

    // MARK: - Cat Frames (expanded view)

    private static func catFrames(mood: PetMood) -> [String] {
        switch mood {
        case .hatching:
            return [
                """
                   *  .  *
                    /\\_/\\
                   ( -.- )  z
                    > ^ <
                   *  .  *
                """,
                """
                  .  *  .
                    /\\_/\\
                   ( -.- ) z
                    > ^ <
                  *  .  *  .
                """,
            ]

        case .happy:
            return [
                """
                   ★  ·  ★
                    /\\_/\\
                   ( ^.^ )
                    > ^ <
                    · ★ ·
                """,
                """
                  ·  ★  ·
                    /\\_/\\
                   ( ^.^ )/
                    > ^ <
                   ★ · ★
                """,
                """
                   ★  ·
                    /\\_/\\
                   ( ^w^ )
                    > ^ <
                  · ★ · ★
                """,
            ]

        case .content:
            return [
                """
                    ·  .  ·
                     /\\_/\\
                    ( o.o )
                     > ^ <
                    ·     ·
                """,
                """
                   .  ·  .
                     /\\_/\\
                    ( -.- )
                     > ^ <
                    .     .
                """,
            ]

        case .hungry:
            return [
                """
                     /\\_/\\
                    ( >.< )
                     > ^ <
                       ?
                """,
                """
                     /\\_/\\
                    ( >o< )
                     > ^ <
                      ?!
                """,
            ]

        case .sad:
            return [
                """
                     /\\_/\\
                    ( ;_; )
                     > ^ <
                       .
                """,
                """
                     /\\_/\\
                    ( T.T )
                     > ^ <
                      ..
                """,
            ]

        case .eating:
            return [
                """
                     /\\_/\\
                    ( o.o ) ~🍖
                     > ^ <
                """,
                """
                     /\\_/\\
                    ( -.- ) 🍖
                     > ^ <
                """,
                """
                     /\\_/\\
                    ( ^.^ )  ♪
                     > ^ <
                """,
            ]

        case .playing:
            return [
                """
                  ♪  /\\_/\\
                    ( ^o^ )/
                     > ^ <
                       ♫
                """,
                """
                     /\\_/\\  ♫
                   \\( ^o^ )
                     > ^ <
                      ♪
                """,
                """
                  ♫  /\\_/\\
                    ( ^.^ )
                     > ^ <  ♪
                """,
            ]

        case .sleeping:
            return [
                """
                     /\\_/\\   z
                    ( -.- )
                     > ^ <
                """,
                """
                     /\\_/\\  zZ
                    ( -.- )
                     > ^ <
                """,
                """
                     /\\_/\\ zZz
                    ( -.- )
                     > ^ <
                """,
            ]

        case .sick:
            return [
                """
                     /\\_/\\
                    ( @.@ )
                     > ^ < ~
                       💧
                """,
                """
                     /\\_/\\
                    ( @_@ )
                     > ^ <
                      💧
                """,
            ]

        case .dead:
            return [
                """
                     /\\_/\\
                    ( x.x )
                     > ^ <
                     R.I.P.
                """,
            ]
        }
    }
}
