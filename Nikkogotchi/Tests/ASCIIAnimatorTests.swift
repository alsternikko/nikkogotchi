import XCTest
@testable import Nikkogotchi

final class ASCIIAnimatorTests: XCTestCase {
    func testAnimatorStartsWithFirstFrame() {
        let animator = ASCIIAnimator()
        let frames = ["frame1", "frame2", "frame3"]
        animator.setFrames(frames, interval: 1.0)
        XCTAssertEqual(animator.currentFrame, "frame1")
    }

    func testAnimatorHandlesEmptyFrames() {
        let animator = ASCIIAnimator()
        animator.setFrames([], interval: 1.0)
        XCTAssertEqual(animator.currentFrame, "")
    }

    func testAnimatorHandlesSingleFrame() {
        let animator = ASCIIAnimator()
        animator.setFrames(["only_frame"], interval: 1.0)
        XCTAssertEqual(animator.currentFrame, "only_frame")
    }

    func testFrameIntervalMapping() {
        XCTAssertEqual(ASCIIAnimator.interval(for: .eating), Constants.Animation.eatingFrameInterval)
        XCTAssertEqual(ASCIIAnimator.interval(for: .sleeping), Constants.Animation.sleepingFrameInterval)
        XCTAssertEqual(ASCIIAnimator.interval(for: .happy), Constants.Animation.happyFrameInterval)
        XCTAssertEqual(ASCIIAnimator.interval(for: .content), Constants.Animation.idleFrameInterval)
    }

    func testAllSpeciesHaveFramesForAllMoods() {
        let moods: [PetMood] = [.happy, .content, .hungry, .sad, .eating, .playing, .sleeping, .sick, .dead, .hatching]

        for species in PetSpecies.allCases {
            for mood in moods {
                let frames = ASCIIArtLibrary.frames(species: species, mood: mood, compact: false)
                XCTAssertFalse(frames.isEmpty, "\(species) should have frames for \(mood)")

                let compactFrames = ASCIIArtLibrary.frames(species: species, mood: mood, compact: true)
                XCTAssertFalse(compactFrames.isEmpty, "\(species) should have compact frames for \(mood)")
            }
        }
    }

    func testFoodTypeProperties() {
        // Verify meal has expected properties
        XCTAssertEqual(FoodType.meal.hungerRestore, 2)
        XCTAssertEqual(FoodType.meal.happinessRestore, 0)

        // Verify snack has expected properties
        XCTAssertEqual(FoodType.snack.hungerRestore, 1)
        XCTAssertEqual(FoodType.snack.happinessRestore, 1)

        // Verify junk food has negative health effect
        XCTAssertEqual(FoodType.junkFood.healthEffect, -1)
    }
}
