import XCTest

final class LendSessionTests: XCTestCase {
    private let session = LendSession(
        id: UUID(), profile: LendProfile(name: "Thử"), startDate: .now, endDate: .now + 600
    )

    func testNoDataMeansNoSession() {
        XCTAssertNil(LendSession.decode(nil))
    }

    func testRoundTrip() throws {
        let decoded = try XCTUnwrap(LendSession.decode(JSONEncoder().encode(session)))
        XCTAssertEqual(decoded.id, session.id)
        XCTAssertEqual(decoded.activityName, session.activityName)
        XCTAssertEqual(decoded.phase(), .active)
    }

    /// Dữ liệu hỏng phải giữ máy ở trạng thái khóa, không được mở trang chính.
    func testUnreadableDataStaysLocked() throws {
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(session)) as? [String: Any])
        json.removeValue(forKey: "endDate")
        for data in [Data(), Data("hỏng".utf8), try JSONSerialization.data(withJSONObject: json)] {
            XCTAssertEqual(LendSession.decode(data)?.phase(), .expired)
        }
    }

    /// Chỉ "Gọi nhờ" được bắt đầu khi chưa chọn app.
    func testOnlyCallOnlyProfileMayHaveNoApps() {
        XCTAssertFalse(LendProfile.callOnly.needsApps)
        XCTAssertTrue(LendProfile(name: "Gọi nhờ").needsApps)
    }
}
