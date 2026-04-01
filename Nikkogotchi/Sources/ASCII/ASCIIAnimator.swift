import Foundation
import Combine

/// Cycles through ASCII animation frames at a configurable interval.
final class ASCIIAnimator: ObservableObject {
    @Published var currentFrame: String = ""

    private var frames: [String] = []
    private var frameIndex: Int = 0
    private var timer: AnyCancellable?

    /// Update the animation sequence for a new mood/state.
    func setFrames(_ newFrames: [String], interval: TimeInterval) {
        frames = newFrames
        frameIndex = 0
        currentFrame = frames.first ?? ""

        timer?.cancel()

        guard frames.count > 1 else { return }

        timer = Timer.publish(every: interval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.advanceFrame()
            }
    }

    /// Stop the animation.
    func stop() {
        timer?.cancel()
        timer = nil
    }

    private func advanceFrame() {
        guard !frames.isEmpty else { return }
        frameIndex = (frameIndex + 1) % frames.count
        currentFrame = frames[frameIndex]
    }

    /// Get the appropriate frame interval for a given mood.
    static func interval(for mood: PetMood) -> TimeInterval {
        switch mood {
        case .eating: return Constants.Animation.eatingFrameInterval
        case .sleeping: return Constants.Animation.sleepingFrameInterval
        case .happy, .playing: return Constants.Animation.happyFrameInterval
        default: return Constants.Animation.idleFrameInterval
        }
    }
}
