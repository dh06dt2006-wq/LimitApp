import XCTest

final class LendTimingTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    /// Lúc hệ thống báo hết giờ phải trùng với lúc phiên hết giờ, với mọi thời gian còn lại.
    func testCallbackAlwaysLandsOnSessionEnd() {
        for seconds in stride(from: 1, through: 24 * 3600, by: 7) {
            let end = now + Double(seconds)
            let timing = LendTiming(now: now, end: end)
            XCTAssertEqual(timing.intervalEnd - Double(timing.warningSeconds ?? 0), end, "\(seconds) giây")
            XCTAssertGreaterThan(timing.intervalEnd.timeIntervalSince(now), 15 * 60)
        }
    }

    func testOnlyShortSessionsUseWarning() {
        XCTAssertEqual(LendTiming(now: now, end: now + 5 * 60).warningSeconds, 11 * 60)
        XCTAssertNil(LendTiming(now: now, end: now + 16 * 60).warningSeconds)
        XCTAssertNil(LendTiming(now: now, end: now + 3600).warningSeconds)
    }

    func testExtendingActiveSessionAddsToRemainingTime() {
        let end = LendTiming.extendedEnd(currentEnd: now + 120, expired: false, now: now, minutes: 5)
        XCTAssertEqual(end, now + 420)
    }

    /// Trả máy muộn không được trừ vào thời gian cho thêm.
    func testExtendingExpiredSessionCountsFromNow() {
        let end = LendTiming.extendedEnd(currentEnd: now - 3600, expired: true, now: now, minutes: 5)
        XCTAssertEqual(end, now + 300)
    }

    func testExtensionIsCappedAtOneDay() {
        let end = LendTiming.extendedEnd(currentEnd: now + 86_000, expired: false, now: now, minutes: 30)
        XCTAssertEqual(end, now + 86_400)
    }

    func testPhaseBoundary() {
        XCTAssertEqual(LendPhase(now: now - 1, end: now, markedExpired: false), .active)
        XCTAssertEqual(LendPhase(now: now, end: now, markedExpired: false), .expired)
    }

    func testMarkedExpiredSurvivesClockRollback() {
        XCTAssertEqual(LendPhase(now: now - 3600, end: now, markedExpired: true), .expired)
    }
}
