import XCTest
@testable import MotionAndCodeSwift

final class RainToFlowerTests: XCTestCase {
    func testRainPrecedesGrowthAndPetalsWaitForStem() {
        XCTAssertGreaterThan(RainToFlowerPhase(elapsed: 1).rain, 0.9)
        XCTAssertEqual(RainToFlowerPhase(elapsed: 1).growth, 0)
        XCTAssertEqual(RainToFlowerPhase(elapsed: 2.4).rain, 0)
        XCTAssertEqual(RainToFlowerPhase(elapsed: 3.3).growth, 1)
        XCTAssertEqual(RainToFlowerPhase(elapsed: 3.25).petal(0), 0)
        XCTAssertGreaterThan(RainToFlowerPhase(elapsed: 4).petal(0), RainToFlowerPhase(elapsed: 4).petal(9))
    }

    func testBloomHoldsBeforePetalsDepartAndGardenClearsBeforeWrap() {
        let bloom = RainToFlowerPhase(elapsed: 5.5)
        XCTAssertEqual(bloom.petal(9), 1)
        XCTAssertEqual(bloom.leaves, 1)
        XCTAssertEqual(bloom.drift, 0)
        XCTAssertEqual(bloom.bloomOpacity, 1)
        let clear = RainToFlowerPhase(elapsed: 7.5)
        XCTAssertEqual(clear.bloomOpacity, 0)
        XCTAssertEqual(clear.growth, 0)
        XCTAssertEqual(clear.leaves, 0)
        XCTAssertEqual(clear.rain, 0)
    }

    func testLoopAndInvalidTimeRemainDeterministic() {
        XCTAssertEqual(RainToFlowerPhase(elapsed: 8).time, 0)
        XCTAssertEqual(RainToFlowerPhase(elapsed: 20.5).time, 4.5)
        XCTAssertEqual(RainToFlowerPhase(elapsed: -1).time, 0)
        XCTAssertEqual(RainToFlowerPhase(elapsed: .infinity).time, 0)
        for seconds in stride(from: 0.0, through: 8.0, by: 0.05) {
            let phase = RainToFlowerPhase(elapsed: seconds)
            XCTAssertTrue((0...1).contains(phase.growth))
            XCTAssertTrue((0...1).contains(phase.bloomOpacity))
            XCTAssertEqual(phase.growth, RainToFlowerPhase(elapsed: seconds + 16).growth, accuracy: 0.000001)
        }
    }
}
