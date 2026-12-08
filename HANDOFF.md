# Nikkogotchi – överlämning från Cursor till Claude

Sammanställd 2026-12-08. Allt under "Verifierat idag" är kört och kontrollerat på utvecklarens Mac samma dag. Övrigt bygger på git-historiken, sparade Cursor-planer, den sparade Cursor-chatten och en genomläsning av hela kodbasen.

---

## 0. TL;DR

- **Vad:** En macOS-app i Tamagotchi-stil. Ett ASCII-husdjur (kanin eller katt) bor i ett svart fält som smälter ihop med MacBookens fysiska notch och expanderar vid hover, ungefär som Apples Dynamic Island. Bakom husdjuret finns en animerad ASCII-stjärnhimmel.
- **Status:** V2 ("ASCII Edition") fungerar från början till slut. Fokus har legat på att notchen ska kännas native och på det visuella (form, animation, stjärnhimmel, stöd för flera skärmar). Spelmekaniken finns men är inte balanserad eller putsad.
- **Verifierat idag:** `xcodebuild build` lyckas (Xcode 27.2). Alla 29 enhetstester går igenom.
- **Git:** Allt arbete är committat och pushat till `origin/claude/tamagotchi-widget-planning-qTUsA` (senast 2026-12-08). GitHub speglar alltså det aktuella läget.
- **Byggflöde:** Ändra koden → kör `cd Nikkogotchi && xcodegen generate` om filer har lagts till, tagits bort eller bytt namn → Niklas bygger själv med **Cmd+R i Xcode** och testar på sin egen dator.

---

## 1. Konceptet

**Nikkogotchi** är en Tamagotchi-inspirerad desktop pet för macOS. Den lever i en Dynamic Island-liknande yta högst upp på skärmen.

### Designprinciper (från den ursprungliga planen i Claude-appen)
- **Swift + SwiftUI/AppKit-hybrid.** Native och lätt (mål under 10 MB). Inga externa beroenden.
- **NSPanel**, kantlös och flytande, som overlay över notchen.
- **ASCII-art** i monospace-typsnitt. Färgen följer humöret (grön = glad, orange = hungrig, röd = sjuk, blå = sover, gul = ledsen, grå = död).
- **3 kontextkänsliga knappar**, direkt inspirerade av originalets A/B/C-knappar.
- **4-hjärtans statssystem** (hunger, glädje, hälsa) som är troget originalet, men med komprimerade tider för desktop.
- **Tamagotchi-insikter som styr allt:** Persistens i realtid skapar ansvarskänsla. Enkelhet skapar djup. Omvårdnadens kvalitet avgör utvecklingen. Care mistakes med eskalerande konsekvenser.

### Versioner (obs: omvänd numrering)
- **V2 – ASCII Edition** byggs först. Det är den som finns nu.
- **V1 – Full Edition** byggs sedan på samma arkitektur: mata husdjuret genom att dra filer till det (filtypen avgör maten), belöningar för aktivitet, fler arter, utveckling baserad på omvårdnadskvalitet.

### De 8 implementeringsfaserna (originalplanen) och status
| Fas | Status |
|---|---|
| 1. Scaffolding | ✅ Klar |
| 2. Notch-fönster | ✅ Klar (nu integrerat med den fysiska notchen) |
| 3. Dynamic Island-animation | ✅ Klar (efter många iterationer, se avsnitt 6) |
| 4. ASCII-system | ✅ Klar (kanin och katt, alla humör) |
| 5. State machine | ✅ Klar, men med kända logikluckor (avsnitt 7) |
| 6. Knappar | ✅ Klar (en placeholder kvar) |
| 7. Onboarding | 🟡 Delvis: det finns ett artval, men ingen introduktion |
| 8. Polish | 🟡 Pågår |

---

## 2. Historik och process (tidslinje)

### Fas A – Planering och första bygget i Claude-appen (Code-fliken)
- En planeringsdialog i Claude-appen tog fram designen ovan.
- Claude byggde hela V2 i en session: 30 filer, cirka 2 300 rader, med tester. Commit `ed8e99c` (2026-04-01, författare "Claude"), session: https://claude.ai/code/session_015Pm8exGRfKB7VrW7UVh7LS
- Det var ett **SPM-executable-paket** (`Package.swift`). Det ger ingen `.app`-bundle, så Info.plist, LSUIElement och menyradsikon fungerade inte ordentligt.

### Fas B – Lokal setup i Cursor (2026-04-01 kväll)
Repot klonades till `~/My-projects/nikkogotchi`. Alla commits nedan är gjorda av Niklas med Cursor.

| Commit | Vad |
|---|---|
| `1f329e8` | XcodeGen (`project.yml`) och genererat `.xcodeproj` så att appen blir en riktig `.app`. Fixade en minnesbugg i `PetStore`: `PetLifecycle` skapades som lokal variabel och avallokerades direkt. `onChange` ändrades till syntaxen som är kompatibel med macOS 13. `.gitignore` lades till. |
| `5e546d4` | **Integration med den fysiska notchen.** Exakt notch-geometri via `auxiliaryTopLeftArea`/`auxiliaryTopRightArea` (tidigare hårdkodat 180 px). Fönstrets ovankant sitter i skärmens ovankant, bakom notchen. Fönsternivå `statusBar + 2`. Första versionen av `NotchShape` (med en "flaskhals"). |
| `0bf3554` | Flaskhalsen togs bort. Formen blev en rektangel med enhetlig bredd som animeras från notch-bredd till full bredd. `addQuadCurve` byttes mot `addArc`. Dubbla skuggor (SwiftUI + NSWindow) som gav artefakter i hörnen togs bort. |
| `ef97102` | Övre hörn som svänger utåt. Försök att fixa flimmer vid hover med `withAnimation`. |
| `900a8c2` | Konkava "öron". Fix för kraschen *"The window has been marked as needing another Update"*: `withAnimation` krockade med `NSAnimationContext`. |
| `21b34df` | Öronen pekar utåt rätt. **150 ms fördröjning innan collapse** i `NotchWindowController` mot oscillation vid kanten av tracking area. |
| `7bd1f5f` | Fix för båg-riktningen på vänster öra. `isExpanded` skjuts till nästa run loop. |

### Fas C – Arbete som låg ocommittat (2026-04-01 till 2026-04-15)
Det här arbetet låg ocommittat fram till 2026-12-08. Då committades det som `2d98cf9`, `012915a` och `d66067b` (se avsnitt 8):

1. **Notch-formen blev rätt till slut** (se avsnitt 6.1). Niklas fick ta fram en exakt geometrisk beskrivning och en annoterad SVG (nu i `docs/notch_shape_annotated.svg`) innan det fungerade.
2. **Nytt animationsupplägg:** fönsterramen hoppar direkt till sin nya storlek och SwiftUI animerar formen (se 6.2). Ersätter NSAnimationContext helt.
3. **Stöd för flera skärmar:** `ScreenPreference` (användaren väljer skärm i menyradsmenyn under "Display", sparas i UserDefaults). `ScreenInfo` tar emot ett `NSScreen` i stället för att använda `NSScreen.main`.
4. **`TabShape`** för skärmar utan notch (till exempel Studio Display): samma geometri med konkava axlar, i linje med skärmens ovankant och ovanför menyraden.
5. **Terminalstil:** typsnittet Google Sans Code (bundlat), knappar som `[FEED]`, prompts som `> select pet_species`, statsstaplar med `█`/`░`.
6. **ASCII-stjärnhimmel** via `WKWebView` och `NightSky.html` (se 6.3).
7. **"Fast värld bakom en mask":** stjärnhimlen ligger still och notch-formen bestämmer bara hur mycket som syns.
8. **Layoutbugg fixad:** en fast SwiftUI-ram på stjärnhimlen sköt hela layouten åt vänster och husdjuret hamnade under notchen. Fixen finns i koden (`NotchView.swift`, senast ändrad 2026-04-15). Det finns **ingen bekräftelse från Niklas** om att det ser rätt ut nu.

### Fas D – Paus till december 2026
Inga ändringar efter 2026-04-15. Projektet öppnades om i Cursor som en riktig workspace, och den här överlämningen skrevs.

---

## 3. Arbetsflöde och samarbetsöverenskommelser

- **Niklas** är designer (Figma) och arbetar visuellt. Feedback kommer ofta som skärmdumpar eller Figma-skisser. Han växlar mellan svenska och engelska.
- **Loopen:** AI:n ändrar koden → AI:n kör `xcodegen generate` om filstrukturen har ändrats → Niklas bygger med **Cmd+R i Xcode** och testar visuellt → återkoppling med skärmdump.
- **Uttryckligt krav från Niklas:** *"Make sure to update the Xcode project when we do updates here, in the future."* Om en `.swift`-fil eller resurs läggs till, tas bort eller byter namn måste `cd Nikkogotchi && xcodegen generate` köras. Annars får man "Cannot find X in scope" i Xcode.
- Det har ofta fungerat bäst att **planera först och implementera sedan** (Plan mode → godkännande → Agent mode). Gör ingen ändring i en plan som Niklas har godkänt.
- Commit-meddelanden har varit beskrivande och på engelska, med en sammanfattning och en brödtext som förklarar varför.
- Visuella beslut kräver alltid att Niklas har sett resultatet. En lyckad kompilering räknas inte som klart.

---

## 4. Bygga och köra

### Miljö (verifierat idag)
- macOS 27.2, **Xcode 27.2** (27B52). Planen skrevs med Xcode 26.4 / Swift 6.3, och `project.yml` säger `xcodeVersion: "26.4"`.
- `xcodegen` finns i `/opt/homebrew/bin/xcodegen`.
- Inga externa beroenden.

### Kommandon
```bash
cd ~/My-projects/nikkogotchi/Nikkogotchi
xcodegen generate                       # efter varje ändring av filstrukturen
open Nikkogotchi.xcodeproj              # Niklas kör sedan Cmd+R
# Verifiera från terminalen:
xcodebuild -project Nikkogotchi.xcodeproj -scheme Nikkogotchi -derivedDataPath /tmp/nikko-dd build
xcodebuild -project Nikkogotchi.xcodeproj -scheme Nikkogotchi -derivedDataPath /tmp/nikko-dd test
```

### Viktigt om `project.yml`
- Källkatalogen är `Sources`, men `Resources/**` är exkluderad. `Sources/Resources` läggs in som en **folder reference** i resursfasen. I bundlen hamnar filerna därför under `Contents/Resources/Resources/…`. Det är därför `NightSkyView` letar med `subdirectory: "Resources"`.
- `SWIFT_VERSION: "5"` är satt med flit för att slippa de strikta concurrency-kraven i Swift 6. Koden har inga `@MainActor`-annoteringar.
- Ingen sandbox och ad hoc-signering (`CODE_SIGN_IDENTITY: "-"`).
- `info.properties` i `project.yml` (LSUIElement, NSHighResolutionCapable) **skriver över** `Sources/App/Info.plist` när XcodeGen körs. Nya Info.plist-nycklar ska därför läggas in i `project.yml`, inte direkt i plist-filen.

### SPM-vägen fungerar inte
`swift build` kompilerar men varnar för "5 unhandled files". Resurserna (HTML och typsnitt) kommer inte med, och appen blir ingen riktig `.app`. **Xcode via XcodeGen är den enda giltiga byggvägen.** `Package.swift` och README:ns `swift build`-instruktion är kvar från den första versionen.

---

## 5. Arkitektur

### Filkarta (`Nikkogotchi/Sources/`)
```
App/
  NikkogotchiApp.swift      @main, bara en tom Settings-scen
  AppDelegate.swift         Menyradsikon (hare.fill) och meny: Show/Hide, Display ▸, Reset, Quit
  Info.plist                Genereras från project.yml
Window/
  NotchWindow.swift         NSPanel: borderless, nonactivating, level .statusBar+2, alla Spaces
  NotchWindowController.swift  NSHostingView, hover-tracking, 150 ms collapse-fördröjning, skärmbyten
  DynamicIslandAnimator.swift  ObservableObject: isExpanded, screenHasNotch, ändrar fönsterramen
  NotchPositioning.swift    Ramberäkning: notch-läge och tab-läge
Views/
  NotchView.swift           Rot-ZStack: bakgrund → stjärnhimmel → innehåll. Innehåller även CollapsedView.
  NotchShape.swift          Animerbar form för notch-skärmar (konkava öron, konvexa nedre hörn)
  TabShape.swift            Samma geometri för skärmar utan notch
  NightSkyView.swift        NSViewRepresentable runt en transparent WKWebView
  ExpandedView.swift        Husdjur, StatsView, etikett för stadiet, ButtonBarView
  ButtonBarView.swift       3 knappar i terminalstil
  PetSelectionView.swift    Artval vid första start
  PetView.swift             Kopplar ASCIIAnimator till ASCIIRenderer
Pet/
  PetStats.swift            PetGrowthStage, PetMood, PetState (Codable)
  PetStateMachine.swift     Ren funktion: transition(state, event) -> state
  PetLifecycle.swift        Timer var 30:e sekund, retroaktiv offline-decay
  PetActions.swift          Vilka knappar som visas beroende på humör
  PetSpecies.swift          bunny, cat
ASCII/
  ASCIIArtLibrary.swift     Alla bildrutor per art × humör × kompakt/expanderad
  ASCIIAnimator.swift       Byter bildruta med ett intervall per humör
  ASCIIRenderer.swift       Text i Google Sans Code, färg efter humör
Food/
  FoodType.swift            meal/snack (V2) och 7 filbaserade matsorter (V1)
  FileToFoodMapper.swift    Filändelse → mat, filstorlek → multiplikator (V1, används inte än)
Persistence/
  PetStore.swift            ObservableObject, JSON i ~/Library/Application Support/Nikkogotchi/pet_state.json, autosave med 10 s debounce
Utilities/
  Constants.swift           Alla mått, tider, färger och typsnitt
  ScreenInfo.swift          Geometri för notch och skärm (per NSScreen)
  ScreenPreference.swift    Vald skärm via CGDirectDisplayID i UserDefaults ("preferredDisplayID")
Resources/
  NightSky.html             Canvas-animation
  Fonts/GoogleSansCode-*.ttf, OFL.txt
Tests/
  PetStateMachineTests (17), PetLifecycleTests (6), ASCIIAnimatorTests (6)
```

### Dataflöde
```mermaid
graph TD
  App[NikkogotchiApp @main] --> AD[AppDelegate]
  AD --> Menu[NSStatusItem-meny]
  AD --> PS[PetStore]
  AD --> NWC[NotchWindowController]
  Menu -- Display-val --> SP[ScreenPreference] --> SI[ScreenInfo] --> NP[NotchPositioning]
  NWC --> NW[NotchWindow NSPanel]
  NWC --> DIA[DynamicIslandAnimator]
  DIA -- setFrame --> NW
  NWC --> NV[NotchView]
  NV --> Shape[NotchShape / TabShape]
  NV --> Sky[NightSkyView → WKWebView → NightSky.html]
  NV --> CV[CollapsedView] & EV[ExpandedView] & Sel[PetSelectionView]
  EV --> PV[PetView] & SV[StatsView] & BB[ButtonBarView]
  BB -- PetEvent --> PS
  PS --> FSM[PetStateMachine]
  PS --> LC[PetLifecycle 30 s tick]
```

### Fönster- och animationsmodellen (viktig, svår att få rätt)
- **Expand:** `window.setFrame(expandedFrame)` sker direkt, sedan sätts `isExpanded = true`. SwiftUI animerar formen till sin nya storlek med en spring (response 0.30, damping 0.75), via `.animation(…, value: isExpanded)` på ZStacken i `NotchView`.
- **Collapse:** `isExpanded = false` sätts direkt så att SwiftUI krymper formen inuti det stora fönstret. Efter `animationResponse + 0.05` sekunder krymps fönsterramen till collapsed-storlek.
- Ovankanten ligger alltid i `screen.maxY`. Bara höjd och bredd ändras.
- Det finns en hover-tracking area över hela contentView. `mouseExited` väntar 150 ms innan collapse.
- Tap på hela vyn växlar mellan lägena. Knapparna tar emot tap före det.

### Mått (`Constants.Window`)
| | Notch-skärm | Skärm utan notch (tab) |
|---|---|---|
| Collapsed | bredd = notch-bredd + 2×20, höjd = notch-höjd + 30 | 220 × 30 |
| Expanded | 360 × (notch-höjd + 260) | 360 × 260 |
| Konkav axelradie | 6 → 16 (collapsed → expanded) | 6 → 16 |
| Konvex nedre hörnradie | 18 | 18 |

### Spelmekanik (siffror)
- **Stats:** hunger, glädje och hälsa, 0–4 vardera. Start 4/4/4.
- **Tillväxt:** ägg 3 min → baby 20 min → barn 2 h → tonåring 4 h → vuxen (permanent).
- **Hunger-decay (sekunder per hjärta):** baby 180, barn 1 800, tonåring 2 700, vuxen 3 600. **Glädje:** 240 / 2 400 / 3 000 / 4 500. Ägget har ingen decay.
- **Svält:** när hunger = 0 förlorar husdjuret 1 hälsa **per tick (30 s)** och blir sjukt.
- **Död:** hälsa ≤ 0, eller `careMistakes` ≥ 5.
- **Offline:** decay räknas retroaktivt, max 24 h, och ignoreras om frånvaron var under 60 s.
- **Knappar:** som standard Feed/Play/Sleep. Sjuk: Medicine/Feed/Pet. Sover: Wake Up/Pet/Status (Status är en placeholder som skickar `.petted`). Ägg: inga knappar. Död: New Pet.
- **Mat via knapp:** `meal` (+2 hunger). Play ger +2 glädje och −1 hunger. Medicine ger +2 hälsa, men bara när husdjuret är sjukt.

---

## 6. Utmaningar och lärdomar

### 6.1 Notch-formen (tog längst tid)
AI-agenter gjorde gång på gång antingen en vanlig avrundad rektangel eller ett konstigt urtag. Lösningen var att beskriva formen exakt:

- **Ovankanten** är helt platt och spänner över **hela** bredden, inklusive vingarna. Formen är **bredare upptill än i kroppen.**
- **Övre hörn = konkav fillet ("concave shoulder").** Bågens **centrum ligger utanför kroppen**, i ytterhörnet `(left, topCR)` respektive `(right, topCR)`. I SVG: `A r r 0 0 0` (sweep-flag 0).
- **Nedre hörn = konvex, vanlig border-radius.** Centrum ligger inuti kroppen. I SVG: `A r r 0 0 1`.
- **Kroppens sidor** är raka och lodräta, och insatta med `topCR` på varje sida.
- **Grundregel:** konkav = bågcentrum utanför formen. Konvex = bågcentrum inuti formen.
- SwiftUI:s `Path.addArc(clockwise:)` är spegelvänd jämfört med vad man ser på skärmen, eftersom y-axeln pekar nedåt. I nuvarande kod: vänster öra 0°→270° och höger öra 270°→180°, båda med `clockwise: true`, vilket ger korta 90°-bågar. Nedre hörnen använder `clockwise: false`. **Ändra inte detta utan att Niklas har sett resultatet.**
- Referens: `docs/notch_shape_annotated.svg` (kopierad från `~/Downloads/notch_shape_annotated.svg`).

### 6.2 Konflikt mellan AppKit- och SwiftUI-animation
- `NSAnimationContext` + `window.animator().setFrame` samtidigt med `withAnimation` gav kraschen *"The window has been marked as needing another Update Constraints in Window pass…"* och dessutom flimmer.
- Försök som inte räckte: `withAnimation`, `DispatchQueue.main.async` runt `isExpanded`, och `.animation()` på ZStacken.
- **Slutlig lösning:** AppKit animerar inte alls. Ramen hoppar direkt till sin storlek, all visuell animation sker i SwiftUI via `animatableData` på formen, och collapse-ramen krymps med fördröjning (se avsnitt 5).

### 6.3 Stjärnhimlen som en fast värld bakom en mask
- Önskat beteende (Niklas Figma-skiss): himlen är en statisk värld förankrad i skärmens ovankant. Collapsed och expanded är bara olika stora fönster in i samma himmel. Stjärnorna får aldrig flytta sig eller skalas om.
- Första versionen ritade om canvas vid `resize`, så stjärnorna hoppade runt.
- Andra försöket gav `NightSkyView` en fast SwiftUI-ram i expanded-storlek. **Det förstörde layouten**: ZStacken blev 360 px bred i det smala collapsed-fönstret, allt hamnade förskjutet åt vänster och husdjuret syntes under notchen.
- **Nuvarande lösning:** canvas har fast storlek, **420×320**, i HTML-koden. Den centreras horisontellt med flexbox och toppjusteras. Det finns ingen resize-listener. WKWebView fyller bara den tillgängliga ytan och klipps med samma form som bakgrunden. Den fasta världen sköts alltså helt i HTML.
- Den transparenta bakgrunden kommer från `setValue(false, forKey: "drawsBackground")`, som är privat KVC. HTML-bakgrunden är `transparent` och det svarta kommer från formen under.

### 6.4 Övrigt
- **Xcode hittar inte nya filer**: lös med `xcodegen generate`. Kvarstående röda fel efter att bygget lyckats är gammalt index: kör Clean Build Folder (Cmd+Shift+K) eller öppna projektet igen.
- **`NSScreen.main` följer tangentbordsfokus**, så husdjuret hoppade mellan skärmar. Det löstes med `ScreenPreference`.
- **Dubbla skuggor** (SwiftUI + NSWindow) gav artefakter. Därför är `hasShadow = false`. Bara `TabShape` har en SwiftUI-skugga.

---

## 7. Kända problem och teknisk skuld (från kodgenomgången 2026-12-08)

### Bör åtgärdas
1. **Google Sans Code registreras aldrig.** `Constants.Fonts.code()` använder `Font.custom("Google Sans Code")`, men det finns ingen `ATSApplicationFontsPath` och inget anrop till `CTFontManagerRegisterFontsForURL`, och typsnittet är inte installerat på datorn. SwiftUI faller då tyst tillbaka på systemtypsnittet, så **terminalstilen syns troligen inte som det var tänkt.** Fix: lägg till `ATSApplicationFontsPath: Resources/Fonts` i `info.properties` i `project.yml` (sökvägen är relativ till `Contents/Resources`) eller registrera typsnittet vid start. Kontrollera sedan att familjenamnet stämmer för variabel-TTF:en.
2. **Offline-decay fungerar inte som tänkt.** `handleTimeTick` jämför mot `Date()` och sätter `lastHungerDecay = Date()`. Loopen i `applyOfflineDecay` ger därför **högst ett hjärta i decay per stat**, oavsett hur länge appen var stängd. Men om hunger når 0 tar varje följande tick 1 hälsa, så husdjuret kan dö direkt vid uppstart. Decay behöver räknas från `elapsed` eller simulerad tid, inte från väggklockan.
3. **Svält är mycket hårt.** −1 hälsa per 30-sekunders-tick betyder död cirka 2 minuter efter att hunger nått 0. Det är ett designbeslut att ta ställning till.
4. **`careMistakes` och `.neglected` används aldrig i appen**, bara i testerna. Care mistakes-systemet från planen är inte inkopplat.
5. **Sömn fryser allt.** När husdjuret sover finns ingen åldring, ingen decay och ingen automatisk väckning, vilket går att utnyttja. "Status"-knappen är en placeholder.
6. **Ingen bekräftelse på layoutfixen** (husdjuret under notchen och förskjutningen åt vänster i collapsed-läge). Be Niklas om en skärmdump.

### Mindre saker
- Att `eating`/`playing` återgår till normalt humör sköts i `ButtonBarView` med `asyncAfter`, alltså i vylagret. Det borde ligga i store eller state machine.
- `FoodType.mysteryBox` slumpar ett nytt värde vid varje anrop till en property, så värdena blir inkonsekventa. `FileToFoodMapper` och V1-maten används inte än.
- `NotchPositioning.repositionWindow(_:expanded:)` är död kod. Den använder dessutom `animate: true`, vilket skulle återinföra animationskonflikten.
- Stjärnhimlens canvas skalas inte med `devicePixelRatio` och blir suddig på Retina. Den använder `monospace` i stället för Google Sans Code, och `requestAnimationFrame` körs hela tiden, även när fönstret är dolt, vilket kostar energi. Storleken 420×320 är hårdkodad och måste hållas i synk med expanded-måtten.
- I expanded-läge på notch-skärmar är `contentTopPadding` bara 8 pt. Kontrollera att översta delen av husdjuret inte hamnar bakom den fysiska notchen.
- Den genomskinliga delen av fönstret (utanför formen) fångar fortfarande musklick, och tracking area täcker hela fönstret.
- Emojis i ASCII-art (🍖 💧) förstör monospace-justeringen.
- README är föråldrad: den beskriver `swift build` och en pill under menyraden.
- `project.yml` har `xcodeVersion: "26.4"` men datorn kör Xcode 27.2. Det fungerar i dag.

---

## 8. Git-läge

- **Branch:** `claude/tamagotchi-widget-planning-qTUsA`. Den är också default-branch på GitHub. Det finns inga andra brancher.
- **Remote:** `https://github.com/alsternikko/nikkogotchi.git`. Lokalt och remote är i synk.
- **Fram till 2026-12-08** hade remote bara `ed8e99c`. Då pushades de 7 Cursor-commitsen från april och det ocommittade arbetet, uppdelat i fyra commits:
  - `2d98cf9` – val av skärm, TabShape, slutlig notch-geometri och det nya animationsupplägget
  - `012915a` – terminalstil och Google Sans Code
  - `d66067b` – stjärnhimmel, NotchView och det regenererade Xcode-projektet
  - `37203d8` – HANDOFF.md, CLAUDE.md och `docs/`
- De två första commitsen bygger inte var för sig, eftersom `project.pbxproj` och `NotchView.swift` kom med först i `d66067b`. Läget från och med `d66067b` är verifierat: bygget lyckas och de 29 testerna går igenom.
- `.build/` (SPM) finns lokalt men är gitignorerad.

---

## 9. Föreslagna nästa steg (i prioritetsordning)

1. ~~Committa och pusha allt~~ (klart 2026-12-08).
2. Låt Niklas bekräfta visuellt att layoutfixen i collapsed-läge fungerar.
3. Registrera Google Sans Code (avsnitt 7.1).
4. Rätta offline-decay och ta ställning till hur hård svälten ska vara (7.2–7.3).
5. Koppla in care mistakes (till exempel en tidsgräns när en stat har stått på 0 för länge) och lägg till automatisk väckning från sömn.
6. Putsa stjärnhimlen: Retina-skalning, pausa när fönstret är dolt, samma typsnitt.
7. Onboarding (fas 7) och polish (fas 8).
8. V1: drag-and-drop av filer för att mata husdjuret (`FileToFoodMapper` finns redan), aktivitetsövervakning, fler arter, utveckling baserad på omvårdnad.

---

## 10. Referenser utanför repot

| Vad | Var |
|---|---|
| Sparade Cursor-planer (8 st.) | `~/.cursor/plans/`: `nikkogotchi_local_xcode_setup_*`, `notch-integrated_window_design_*`, `fix_notch_shape_issues_*`, `notch_polish_and_animation_*`, `concave_notch_ears_and_crash_fix_*`, `multi-screen_notch_adaptation_*`, `ascii_night_sky_background_*`, `fixed_night_sky_mask_*` |
| Skärmdumpar från buggrapporter (2026-04-02) | `~/.cursor/projects/Users-niklaskarlsson-My-projects-nikkogotchi/assets/` |
| Annoterad notch-SVG (original) | `~/Downloads/notch_shape_annotated.svg` (kopia i `docs/`) |
| Ursprunglig Claude-session | https://claude.ai/code/session_015Pm8exGRfKB7VrW7UVh7LS |
| Pet-data under körning | `~/Library/Application Support/Nikkogotchi/pet_state.json` |
| Vald skärm | UserDefaults för `com.nikkogotchi.app`, nyckel `preferredDisplayID` |
