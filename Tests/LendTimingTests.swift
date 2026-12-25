import XCTest

final class LendTimingTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    /// Lúc hệ thống báo hết giờ phải trùng với lúc phiên hết giờ, với mọi thời lượng.
    func testCallbackAlwaysLandsOnSessionEnd() {
        for minutes in LendTiming.allowedMinutes {
            let timing = LendTiming(start: start, minutes: minutes)
            let callback = timing.intervalEnd.addingTimeInterval(-Double((timing.warningMinutes ?? 0) * 60))
            XCTAssertEqual(callback, timing.sessionEnd, "\(minutes) phút")
            XCTAssertEqual(timing.sessionEnd.timeIntervalSince(start), Double(minutes * 60))
            XCTAssertGreaterThan(timing.intervalEnd.timeIntervalSince(start), 15 * 60)
        }
    }

    func testOnlyShortSessionsUseWarning() {
        XCTAssertEqual(LendTiming(start: start, minutes: 5).warningMinutes, 11)
        XCTAssertEqual(LendTiming(start: start, minutes: 15).warningMinutes, 1)
        XCTAssertNil(LendTiming(start: start, minutes: 16).warningMinutes)
        XCTAssertNil(LendTiming(start: start, minutes: 60).warningMinutes)
    }

    func testPhaseBoundary() {
        XCTAssertEqual(LendPhase(now: start.addingTimeInterval(-1), end: start, markedExpired: false), .active)
        XCTAssertEqual(LendPhase(now: start, end: start, markedExpired: false), .expired)
    }

    func testMarkedExpiredSurvivesClockRollback() {
        XCTAssertEqual(LendPhase(now: start.addingTimeInterval(-3600), end: start, markedExpired: true), .expired)
    }
}
