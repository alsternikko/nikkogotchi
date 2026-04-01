import Foundation
import Combine

/// Central store for pet state. Processes events through the state machine,
/// persists to disk, and publishes changes for SwiftUI observation.
final class PetStore: ObservableObject {
    @Published var petState: PetState
    @Published var hasChosenPet: Bool

    private var lifecycle: PetLifecycle?
    private var saveDebounce: AnyCancellable?

    private static let saveURL: URL = {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let appDir = appSupport.appendingPathComponent("Nikkogotchi", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)
        return appDir.appendingPathComponent("pet_state.json")
    }()

    init() {
        if let loaded = PetStore.loadFromDisk() {
            self.petState = loaded
            self.hasChosenPet = true
        } else {
            self.petState = PetState.newPet(species: .bunny)
            self.hasChosenPet = false
        }

        setupLifecycle()
        setupAutosave()
    }

    private func setupLifecycle() {
        let lc = PetLifecycle(petStore: self)
        if hasChosenPet {
            lc.applyOfflineDecay()
            lc.start()
        }
        self.lifecycle = lc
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

        lifecycle?.stop()
        let lc = PetLifecycle(petStore: self)
        lc.start()
        self.lifecycle = lc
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
