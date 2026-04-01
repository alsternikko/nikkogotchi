import Foundation
import Combine

/// Drives the pet's lifecycle with a repeating timer.
/// Sends time tick events to the PetStore at regular intervals.
final class PetLifecycle {
    private var timer: AnyCancellable?
    private weak var petStore: PetStore?
    private let tickInterval: TimeInterval

    init(petStore: PetStore, tickInterval: TimeInterval = Constants.Lifecycle.tickInterval) {
        self.petStore = petStore
        self.tickInterval = tickInterval
    }

    /// Start the lifecycle timer.
    func start() {
        timer = Timer.publish(every: tickInterval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, let store = self.petStore else { return }
                store.processEvent(.timeTick(elapsed: self.tickInterval))
            }
    }

    /// Stop the lifecycle timer.
    func stop() {
        timer?.cancel()
        timer = nil
    }

    /// Apply retroactive decay for time the app was closed.
    func applyOfflineDecay() {
        guard let store = petStore else { return }
        let state = store.petState
        guard state.isAlive else { return }

        let offlineDuration = Date().timeIntervalSince(state.lastSaveTime)
        guard offlineDuration > 60 else { return } // Ignore very short offline periods

        // Cap at grace period
        let effectiveDuration = min(offlineDuration, Constants.Lifecycle.maxOfflineGrace)

        // Calculate how many ticks worth of decay
        let ticks = Int(effectiveDuration / tickInterval)
        for _ in 0..<ticks {
            store.processEvent(.timeTick(elapsed: tickInterval))
            if !store.petState.isAlive { break }
        }
    }
}
