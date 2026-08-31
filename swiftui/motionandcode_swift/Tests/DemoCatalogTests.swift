import XCTest

@testable import MotionAndCodeSwift

final class DemoCatalogTests: XCTestCase {
  func testCatalogIsNewestFirstAndUnique() {
    XCTAssertEqual(DemoCatalog.all.count, 4)
    XCTAssertEqual(DemoCatalog.all.first?.id, .listeningPulse)
    XCTAssertEqual(DemoCatalog.all.first?.number, 4)
    XCTAssertEqual(DemoCatalog.all.last?.id, .appleMusic)
    XCTAssertEqual(DemoCatalog.all.last?.number, 1)
    XCTAssertEqual(Set(DemoCatalog.all.map(\.id)).count, 4)
  }

  func testStepCounterMilestonesAndCompletion() {
    let start = StepCounterPhase(elapsed: 0)
    let middle = StepCounterPhase(elapsed: 4.6)
    let complete = StepCounterPhase(elapsed: 7.4)

    XCTAssertEqual(start.steps, StepCounterPhase.startSteps)
    XCTAssertGreaterThanOrEqual(middle.steps, 8_000)
    XCTAssertLessThan(middle.steps, StepCounterPhase.goalSteps)
    XCTAssertEqual(complete.steps, StepCounterPhase.goalSteps)
    XCTAssertTrue(complete.isCelebrating)
  }

  func testListeningPulsePhaseBoundariesAndResult() {
    XCTAssertEqual(ListeningPhase(elapsed: 0).stage, .idle)
    XCTAssertEqual(ListeningPhase(elapsed: 1).stage, .listening)
    XCTAssertEqual(ListeningPhase(elapsed: 5).stage, .surge)
    XCTAssertEqual(ListeningPhase(elapsed: 6).stage, .match)

    let result = ListeningPhase(elapsed: 7)
    XCTAssertEqual(result.stage, .result)
    XCTAssertEqual(result.resultProgress, 1)
    XCTAssertTrue(result.hasMatch)
    XCTAssertEqual(result.accessibilityValue, "Midnight Signals by Nova Lane")

    let dissolve = ListeningPhase(elapsed: 10)
    XCTAssertEqual(dissolve.stage, .dissolve)
    XCTAssertTrue(dissolve.hasMatch)
    XCTAssertFalse(ListeningPhase(elapsed: 1).hasMatch)
    XCTAssertEqual(ListeningPhase(elapsed: 11.2).stage, .idle)
  }
}
