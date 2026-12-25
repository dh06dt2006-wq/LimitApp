import Foundation

/// Tính lịch cho DeviceActivity.
///
/// iOS từ chối lịch ngắn hơn 15 phút. Khi thời gian còn lại ngắn hơn, ta đăng ký lịch dài hơn
/// rồi dùng `warningTime` để hệ thống gọi extension đúng lúc hết giờ.
struct LendTiming: Equatable {
    static let maximumMinutes = 24 * 60
    /// 15 phút là mức tối thiểu của iOS, cộng 1 phút dự phòng do làm tròn giây.
    static let minimumInterval: TimeInterval = 16 * 60

    /// Lúc lịch đăng ký với hệ thống kết thúc (>= lúc hết giờ).
    let intervalEnd: Date
    /// Khoảng cảnh báo trước `intervalEnd`; nil nếu không cần.
    let warningSeconds: Int?

    init(now: Date, end: Date) {
        intervalEnd = max(end, now.addingTimeInterval(Self.minimumInterval))
        let warning = Int(intervalEnd.timeIntervalSince(end))
        warningSeconds = warning > 0 ? warning : nil
    }

    /// Giờ kết thúc mới khi cho thêm giờ: cộng vào phần còn lại, hoặc tính từ bây giờ nếu đã hết.
    /// Không bao giờ vượt quá 24 giờ kể từ bây giờ.
    static func extendedEnd(currentEnd: Date, expired: Bool, now: Date, minutes: Int) -> Date {
        let base = expired ? now : max(currentEnd, now)
        return min(
            base.addingTimeInterval(TimeInterval(minutes * 60)),
            now.addingTimeInterval(TimeInterval(maximumMinutes * 60))
        )
    }
}

enum LendPhase: Equatable {
    case active
    case expired

    /// `markedExpired` được ghi khi hệ thống báo hết giờ, nên không tự quay lại `active`
    /// kể cả khi đồng hồ máy bị chỉnh lùi.
    init(now: Date, end: Date, markedExpired: Bool) {
        self = markedExpired || now >= end ? .expired : .active
    }
}
