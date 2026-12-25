import ActivityKit
import Foundation
import UserNotifications

enum StartError: LocalizedError {
    case noPasscode, noProfile

    var errorDescription: String? {
        switch self {
        case .noPasscode: String(localized: "Hãy đặt mật mã cho iPhone trước. LimitApp cần mật mã hoặc Face ID để xác nhận chủ máy.")
        case .noProfile: String(localized: "Chưa có kịch bản nào. Hãy mở LimitApp và tạo một kịch bản.")
        }
    }
}

/// Đường đi chung cho giao diện và Phím tắt: đổi phiên, rồi cập nhật nhắc giờ và đếm ngược.
/// Chạy trên main actor để hai lệnh bắt đầu gần nhau (chạm đúp, phím tắt) không cùng lọt qua.
@MainActor
enum LendCoordinator {
    private static let reminderID = "lend.ending"

    static func start(_ profile: LendProfile) async throws {
        guard OwnerAuth.isAvailable else { throw StartError.noPasscode }
        try LendController.start(profile)
        await syncSurfaces()
    }

    static func extend(minutes: Int) async throws {
        try LendController.extend(minutes: minutes)
        await syncSurfaces()
    }

    static func end() async {
        LendController.end()
        await syncSurfaces()
    }

    private static func syncSurfaces() async {
        let session = LendStore.session
        scheduleReminder(for: session)
        await syncLiveActivity(with: session)
    }

    private static func scheduleReminder(for session: LendSession?) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [reminderID])
        guard let session else { return }
        let delay = session.endDate.timeIntervalSinceNow - 60
        guard delay > 0 else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Còn 1 phút")
        content.body = String(localized: "Sắp hết giờ mượn máy, các app sẽ bị khóa.")
        content.sound = .default
        center.add(UNNotificationRequest(
            identifier: reminderID, content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        ))
    }

    /// Đếm ngược chỉ là phần hiển thị: nếu người dùng tắt Live Activity thì phiên vẫn chạy bình thường.
    private static func syncLiveActivity(with session: LendSession?) async {
        let running = Activity<LendActivityAttributes>.activities
        guard let session else {
            for activity in running { await activity.end(nil, dismissalPolicy: .immediate) }
            return
        }
        let content = ActivityContent(
            state: LendActivityAttributes.ContentState(endDate: session.endDate), staleDate: session.endDate
        )
        if let activity = running.first(where: { $0.activityState == .active || $0.activityState == .stale }) {
            await activity.update(content)
        } else {
            let attributes = LendActivityAttributes(
                name: session.profile.name, symbol: session.profile.symbol, startDate: session.startDate
            )
            _ = try? Activity.request(attributes: attributes, content: content)
        }
    }
}
