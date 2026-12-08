# CLAUDE.md – Nikkogotchi

Read `HANDOFF.md` first for the full history, architecture, known issues and next steps.

## What this is
A macOS Tamagotchi-style ASCII pet living in a black shape that merges with the MacBook's physical notch (Dynamic Island behaviour). Swift + SwiftUI/AppKit, macOS 13+, no dependencies.

## Working rules
- After adding, removing or renaming any file under `Nikkogotchi/Sources` or `Nikkogotchi/Tests`, run `cd Nikkogotchi && xcodegen generate`. The `.xcodeproj` is generated from `project.yml`; never hand-edit `project.pbxproj`.
- Add Info.plist keys under `info.properties` in `project.yml` — XcodeGen overwrites `Sources/App/Info.plist`.
- Build via Xcode only (`swift build` does not bundle resources). Verify with:
  `xcodebuild -project Nikkogotchi.xcodeproj -scheme Nikkogotchi -derivedDataPath /tmp/nikko-dd build` (and `test`).
- The user (Niklas) runs the app himself with Cmd+R in Xcode and judges visual changes from screenshots. A visual change is not done until he has seen it.
- Do not change the arc construction in `NotchShape` / `TabShape` (concave top shoulders, convex bottom corners) without explicit approval — see `docs/notch_shape_annotated.svg`.
- Do not reintroduce `NSAnimationContext` / animated `setFrame` for expand/collapse: the window frame snaps, SwiftUI animates the shape.
- The night sky's "fixed world" lives in `NightSky.html` (fixed 420×320 canvas); do not give `NightSkyView` a fixed SwiftUI frame — it breaks the collapsed layout.
- Swift language mode is 5 on purpose.
- The user writes in Swedish or English; answer in the language he uses.
