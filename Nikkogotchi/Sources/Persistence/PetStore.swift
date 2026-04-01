import Foundation
import Combine

/// Central store for pet state. Processes events through the state machine,
/// persists to disk, and publishes changes for SwiftUI observation.
final class PetStore: ObservableObject {
    @Published var petState: PetState
    @Published var hasChosenPet: Bool

    private let lifecycle: PetLifecycle
    private var saveDebounce: AnyCancellable?

    private static let saveURL: URL = {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = appSupport.appendingPathComponent("Nikkogotchi", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        return appDir.appendingPathComponent("pet_state.json")
    }()

    init() {
        // Try to load saved state
        if let loaded = PetStore.loadFromDisk() {
            self.petState = loaded
            self.hasChosenPet = true
        } else {
            self.petState = PetState.newPet(species: .bunny)
            self.hasChosenPet = false
        }

        self.lifecycle = PetLifecycle(petStore: nil)

        // Set lifecycle's petStore reference after init
        // (PetLifecycle holds a weak reference)
        setupLifecycle()
        setupAutosave()
    }

    private func setupLifecycle() {
        let lc = PetLifecycle(petStore: self)
        // Store reference (lifecycle is let, so we use a workaround)
        // Actually, let's just start the cycle
        if hasChosenPet {
            lc.applyOfflineDecay()
            lc.start()
        }
        // Keep a reference via saveDebounce area - lifecycle object lives via the timer's closure
        _ = lc // Lifecycle keeps itself alive via its timer's strong self-reference
    }

    private func setupAutosave() {
        saveDebounce = $petState
            .debounce(for: .seconds(10), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.save()
            }
    }

    // MARK: - Event Processing

    func processEvent(_ event: PetEvent) {
        petState = PetStateMachine.transition(state: petState, event: event)
    }

    // MARK: - Pet Selection

    func choosePet(species: PetSpecies) {
        petState = PetState.newPet(species: species)
        hasChosenPet = true
        save()

        let lc = PetLifecycle(petStore: self)
        lc.start()
    }

    // MARK: - Reset

    func reset() {
        petState = PetState.newPet(species: petState.species)
        save()
    }

    // MARK: - Persistence

    func save() {
        petState.lastSaveTime = Date()
        do {
            let data = try JSONEncoder().encode(petState)
            try data.write(to: PetStore.saveURL, options: .atomic)
        } catch {
            print("Failed to save pet state: \(error)")
        }
    }

    private static func loadFromDisk() -> PetState? {
        guard let data = try? Data(contentsOf: saveURL) else { return nil }
        return try? JSONDecoder().decode(PetState.self, from: data)
    }
}
