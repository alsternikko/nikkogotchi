import XCTest
@testable import Nikkogotchi

final class PetStateMachineTests: XCTestCase {
    func testNewPetStartsAsEgg() {
        let state = PetState.newPet(species: .bunny)
        XCTAssertEqual(state.growthStage, .egg)
        XCTAssertEqual(state.mood, .hatching)
        XCTAssertTrue(state.isAlive)
        XCTAssertEqual(state.hunger, 4)
        XCTAssertEqual(state.happiness, 4)
        XCTAssertEqual(state.health, 4)
        XCTAssertEqual(state.careMistakes, 0)
    }

    func testFeedingRestoresHunger() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .baby
        state.mood = .content
        state.hunger = 1

        let next = PetStateMachine.transition(state: state, event: .fed(.meal))
        XCTAssertEqual(next.hunger, 3) // meal restores +2
        XCTAssertEqual(next.mood, .eating)
    }

    func testSnackRestoresHungerAndHappiness() {
        var state = PetState.newPet(species: .cat)
        state.growthStage = .child
        state.mood = .content
        state.hunger = 2
        state.happiness = 2

        let next = PetStateMachine.transition(state: state, event: .fed(.snack))
        XCTAssertEqual(next.hunger, 3) // snack restores +1
        XCTAssertEqual(next.happiness, 3) // snack restores +1
    }

    func testPlayIncreasesHappinessDecreasesHunger() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .child
        state.mood = .content
        state.happiness = 2
        state.hunger = 3

        let next = PetStateMachine.transition(state: state, event: .played)
        XCTAssertEqual(next.happiness, 4) // play +2
        XCTAssertEqual(next.hunger, 2)    // play -1
        XCTAssertEqual(next.mood, .playing)
    }

    func testCantFeedEgg() {
        let state = PetState.newPet(species: .bunny)
        XCTAssertEqual(state.growthStage, .egg)

        let next = PetStateMachine.transition(state: state, event: .fed(.meal))
        XCTAssertEqual(next.hunger, 4) // No change
    }

    func testCantPlayWhileSleeping() {
        var state = PetState.newPet(species: .cat)
        state.growthStage = .adult
        state.mood = .sleeping
        state.happiness = 1

        let next = PetStateMachine.transition(state: state, event: .played)
        XCTAssertEqual(next.happiness, 1) // No change
        XCTAssertEqual(next.mood, .sleeping)
    }

    func testMedicineHealsWhenSick() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .adult
        state.mood = .sick
        state.health = 1

        let next = PetStateMachine.transition(state: state, event: .gaveMedicine)
        XCTAssertEqual(next.health, 3) // medicine +2
        XCTAssertNotEqual(next.mood, .sick)
    }

    func testMedicineDoesNothingWhenNotSick() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .adult
        state.mood = .content
        state.health = 2

        let next = PetStateMachine.transition(state: state, event: .gaveMedicine)
        XCTAssertEqual(next.health, 2) // No change
    }

    func testNeglectIncreasesCareMistakes() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .adult
        state.mood = .content
        state.careMistakes = 3

        let next = PetStateMachine.transition(state: state, event: .neglected)
        XCTAssertEqual(next.careMistakes, 4)
        XCTAssertTrue(next.isAlive)
    }

    func testMaxCareMistakesCausesDeath() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .adult
        state.mood = .content
        state.careMistakes = 4 // One away from max (5)

        let next = PetStateMachine.transition(state: state, event: .neglected)
        XCTAssertEqual(next.careMistakes, 5)
        XCTAssertFalse(next.isAlive)
        XCTAssertEqual(next.mood, .dead)
    }

    func testZeroHealthCausesDeath() {
        var state = PetState.newPet(species: .cat)
        state.growthStage = .adult
        state.mood = .content
        state.health = 0

        // Any event should detect health=0 and mark dead
        let next = PetStateMachine.transition(state: state, event: .petted)
        XCTAssertFalse(next.isAlive)
        XCTAssertEqual(next.mood, .dead)
    }

    func testDeadPetIgnoresEvents() {
        var state = PetState.newPet(species: .bunny)
        state.isAlive = false
        state.mood = .dead
        state.hunger = 0

        let next = PetStateMachine.transition(state: state, event: .fed(.meal))
        XCTAssertEqual(next.hunger, 0) // No change — dead pet
        XCTAssertFalse(next.isAlive)
    }

    func testResetRevivesPet() {
        var state = PetState.newPet(species: .bunny)
        state.isAlive = false
        state.mood = .dead

        let next = PetStateMachine.transition(state: state, event: .reset(.cat))
        XCTAssertTrue(next.isAlive)
        XCTAssertEqual(next.species, .cat)
        XCTAssertEqual(next.growthStage, .egg)
        XCTAssertEqual(next.hunger, 4)
    }

    func testStatsClampAtMaximum() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .adult
        state.mood = .content
        state.hunger = 4
        state.happiness = 4

        let next = PetStateMachine.transition(state: state, event: .fed(.meal))
        XCTAssertEqual(next.hunger, 4) // Already max, doesn't exceed
    }

    func testSleepSetsMoodToSleeping() {
        var state = PetState.newPet(species: .bunny)
        state.growthStage = .adult
        state.mood = .content

        let next = PetStateMachine.transition(state: state, event: .slept)
        XCTAssertEqual(next.mood, .sleeping)
    }

    func testWakeUpRestoresHappiness() {
        var state = PetState.newPet(species: .cat)
        state.growthStage = .adult
        state.mood = .sleeping
        state.happiness = 2

        let next = PetStateMachine.transition(state: state, event: .wokeUp)
        XCTAssertEqual(next.happiness, 3) // +1
        XCTAssertNotEqual(next.mood, .sleeping)
    }

    func testGrowthStageComparable() {
        XCTAssertTrue(PetGrowthStage.egg < .baby)
        XCTAssertTrue(PetGrowthStage.baby < .child)
        XCTAssertTrue(PetGrowthStage.child < .teen)
        XCTAssertTrue(PetGrowthStage.teen < .adult)
        XCTAssertFalse(PetGrowthStage.adult < .teen)
    }
}
