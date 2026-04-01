# Nikkogotchi 🐰

A Tamagotchi-inspired virtual pet that lives in your Mac's menu bar as a Dynamic Island-style widget.

## Concept

Nikkogotchi is a macOS desktop pet app that draws inspiration from the classic Tamagotchi experience. Your pet lives in a small pill-shaped widget at the top of your screen, expanding when you hover or click — just like Apple's Dynamic Island.

### Features (V2 — ASCII Edition)

- **ASCII art pets** — Choose between a bunny or cat, rendered in charming monospaced ASCII art
- **Animated states** — Idle breathing, happy bouncing, eating, sleeping, sick, and more
- **Dynamic Island UI** — Compact pill that expands on hover with smooth spring animation
- **3 context-sensitive buttons** — Inspired by the original Tamagotchi's A/B/C interface
- **Real-time lifecycle** — Hunger and happiness decay over time; neglect has consequences
- **Growth stages** — Egg → Baby → Child → Teen → Adult
- **Persistent state** — Your pet remembers its stats between app launches

### Planned (V1 — Full Edition)

- Drag files onto your pet to feed it (file type determines food quality)
- Activity monitoring rewards
- More pet species
- Character evolution based on care quality

## Tech Stack

- **Swift** + **SwiftUI** + **AppKit** (hybrid)
- **NSPanel** for borderless floating overlay
- **Combine** for reactive state management
- **macOS 13 Ventura+** minimum

## Project Structure

```
Nikkogotchi/
├── Sources/
│   ├── App/          # App entry point, delegate, menu bar
│   ├── Window/       # NSPanel, positioning, Dynamic Island animation
│   ├── Views/        # SwiftUI views (NotchView, PetView, ExpandedView, etc.)
│   ├── Pet/          # State machine, stats, lifecycle, species
│   ├── ASCII/        # Art library, animator, renderer
│   ├── Food/         # Food types and file-to-food mapping
│   ├── Persistence/  # Pet state save/load
│   └── Utilities/    # Screen info, constants
└── Tests/            # Unit tests for state machine, lifecycle, animator
```

## Building

Open `Nikkogotchi/` in Xcode or build with Swift Package Manager:

```bash
cd Nikkogotchi
swift build
```

## How It Works

The pet uses a **finite state machine** with two orthogonal axes:
- **Growth stages**: egg → baby → child → teen → adult (time-based progression)
- **Mood states**: happy, content, hungry, sad, sleeping, eating, playing, sick, dead

Stats decay in real-time based on the growth stage (babies need more attention). The 3 action buttons change based on context — feeding when hungry, medicine when sick, wake up when sleeping.

The window is a transparent `NSPanel` positioned at the top-center of the screen, mimicking Apple's Dynamic Island behavior with hover-triggered expand/collapse animations.
