import Foundation
import UserNotifications

enum StartError: LocalizedError {
    case noPasscode

    var errorDescription: String? {
        "Hãy đặt mật mã cho iPhone trước. LimitApp cần mật mã hoặc Face ID để xác nhận chủ máy."
    }
}

/// Đường bắt đầu/kết thúc chung cho giao diện và Phím tắt.
enum LendStarter {
    private static let reminderID = "lend.ending"

    static func start(_ preset: LendPreset) throws {
        guard OwnerAuth.isAvailable else { throw StartError.noPasscode }
        try LendController.start(preset)
        scheduleReminder(minutes: preset.minutes)
    }

    static func end() {
        LendController.end()
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminderID])
    }

    private static func scheduleReminder(minutes: Int) {
        guard minutes > 1 else { return }
        let content = UNMutableNotificationContent()
        content.title = "Còn 1 phút"
        content.body = "Sắp hết giờ mượn máy, các app sẽ bị khóa."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval((minutes - 1) * 60), repeats: false
        )
        UNUserNotificationCenter.current().add(
            UNNotificationRequest(identifier: reminderID, content: content, trigger: trigger)
        )
    }
}
