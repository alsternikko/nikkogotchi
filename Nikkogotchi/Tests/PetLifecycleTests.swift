import XCTest
@testable import Nikkogotchi

final class PetLifecycleTests: XCTestCase {
    func testEggGrowthDuration() {
        XCTAssertEqual(PetGrowthStage.egg.duration, 180) // 3 minutes
    }

    func testBabyGrowthDuration() {
        XCTAssertEqual(PetGrowthStage.baby.duration, 1200) // 20 minutes
    }

    func testAdultHasNoDuration() {
        XCTAssertNil(PetGrowthStage.adult.duration)
    }

    func testGrowthStageProgression() {
        XCTAssertEqual(PetGrowthStage.egg.next, .baby)
        XCTAssertEqual(PetGrowthStage.baby.next, .child)
        XCTAssertEqual(PetGrowthStage.child.next, .teen)
        XCTAssertEqual(PetGrowthStage.teen.next, .adult)
        XCTAssertNil(PetGrowthStage.adult.next)
    }

    func testHungerDecayRatesIncreaseWithAge() {
        // Baby should have faster decay than child
        XCTAssertLessThan(PetGrowthStage.baby.hungerDecayInterval, PetGrowthStage.child.hungerDecayInterval)
        XCTAssertLessThan(PetGrowthStage.child.hungerDecayInterval, PetGrowthStage.teen.hungerDecayInterval)
        XCTAssertLessThan(PetGrowthStage.teen.hungerDecayInterval, PetGrowthStage.adult.hungerDecayInterval)
    }

    func testEggDoesNotDecay() {
        XCTAssertEqual(PetGrowthStage.egg.hungerDecayInterval, .infinity)
        XCTAssertEqual(PetGrowthStage.egg.happinessDecayInterval, .infinity)
    }
}
