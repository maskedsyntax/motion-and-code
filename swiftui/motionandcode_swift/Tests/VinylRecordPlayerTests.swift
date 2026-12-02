import XCTest
@testable import MotionAndCodeSwift

final class VinylRecordPlayerTests: XCTestCase {
  func testNeedleWaitsUntilRecordLandsAndLiftsBeforeReturn() {
    XCTAssertEqual(VinylPhase(elapsed: 1.9).tonearm, 0)
    XCTAssertEqual(VinylPhase(elapsed: 2).placement, 1)
    XCTAssertEqual(VinylPhase(elapsed: 3).tonearm, 1)
    XCTAssertEqual(VinylPhase(elapsed: 6.8).tonearm, 0)
    XCTAssertEqual(VinylPhase(elapsed: 6.8).placement, 1)
    XCTAssertLessThan(VinylPhase(elapsed: 7.4).placement, 1)
  }

  func testLoopReturnsToSleeveAtMatchingOrientation() {
    let end = VinylPhase(elapsed: 7.999)
    let start = VinylPhase(elapsed: 8)
    XCTAssertEqual(end.placement, start.placement)
    XCTAssertEqual(end.sleeveReveal, start.sleeveReveal)
    XCTAssertEqual(end.tonearm, start.tonearm)
    XCTAssertEqual(end.rotation.truncatingRemainder(dividingBy: 360), start.rotation)
    XCTAssertEqual(VinylPhase(elapsed: -2).time, 0)
    XCTAssertEqual(VinylPhase(elapsed: 19).time, 3)
  }

  func testPauseFreezesAndResumePreservesElapsedTime() {
    let origin = Date(timeIntervalSince1970: 100)
    var clock = VinylPlayback(startDate: origin)
    clock.toggle(at: origin.addingTimeInterval(3))
    XCTAssertFalse(clock.isPlaying)
    XCTAssertEqual(clock.elapsed(at: origin.addingTimeInterval(90)), 3)
    clock.toggle(at: origin.addingTimeInterval(90))
    XCTAssertTrue(clock.isPlaying)
    XCTAssertEqual(clock.elapsed(at: origin.addingTimeInterval(92)), 5)
  }
}
