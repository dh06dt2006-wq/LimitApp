import Foundation

/// Tính lịch cho DeviceActivity.
///
/// iOS từ chối lịch ngắn hơn 15 phút. Với phiên ngắn hơn, ta đăng ký lịch dài hơn
/// rồi dùng `warningTime` để hệ thống gọi extension đúng lúc hết giờ.
struct LendTiming: Equatable {
    static let allowedMinutes = 1...(24 * 60)
    /// 15 phút là mức tối thiểu của iOS, cộng 1 phút dự phòng do làm tròn giây.
    static let minimumIntervalMinutes = 16

    /// Lúc phiên cho mượn thực sự hết giờ.
    let sessionEnd: Date
    /// Lúc lịch đăng ký với hệ thống kết thúc (>= sessionEnd).
    let intervalEnd: Date
    /// Khoảng cảnh báo trước `intervalEnd`; nil nếu không cần.
    let warningMinutes: Int?

    init(start: Date, minutes: Int) {
        let intervalMinutes = max(minutes, Self.minimumIntervalMinutes)
        sessionEnd = start.addingTimeInterval(TimeInterval(minutes * 60))
        intervalEnd = start.addingTimeInterval(TimeInterval(intervalMinutes * 60))
        warningMinutes = intervalMinutes > minutes ? intervalMinutes - minutes : nil
    }
}

enum LendPhase: Equatable {
    case active
    case expired

    /// `markedExpired` được ghi khi hệ thống báo hết giờ, nên không bao giờ quay lại `active`
    /// kể cả khi đồng hồ máy bị chỉnh lùi.
    init(now: Date, end: Date, markedExpired: Bool) {
        self = markedExpired || now >= end ? .expired : .active
    }
}
