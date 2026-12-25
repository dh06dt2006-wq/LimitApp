import ManagedSettings
import UserNotifications

/// Xử lý nút bấm trên màn hình chặn. iOS không cho mở thẳng LimitApp từ đây,
/// nên "Xin thêm giờ" gửi thông báo để chủ máy chạm vào.
class LendShieldAction: ShieldActionDelegate {
    override func handle(
        action: ShieldAction, for application: ApplicationToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) { respond(to: action, completionHandler) }

    override func handle(
        action: ShieldAction, for webDomain: WebDomainToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) { respond(to: action, completionHandler) }

    override func handle(
        action: ShieldAction, for category: ActivityCategoryToken,
        completionHandler: @escaping (ShieldActionResponse) -> Void
    ) { respond(to: action, completionHandler) }

    private func respond(to action: ShieldAction, _ completionHandler: @escaping (ShieldActionResponse) -> Void) {
        LendController.expireIfOverdue()
        guard action == .secondaryButtonPressed else { return completionHandler(.close) }
        LendStore.moreTimeRequested = true

        let content = UNMutableNotificationContent()
        content.title = String(localized: "Xin thêm giờ mượn máy")
        content.body = String(localized: "Chủ máy chạm vào đây để cho thêm giờ hoặc kết thúc.")
        content.sound = .default
        let request = UNNotificationRequest(identifier: "lend.request", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request) { _ in
            completionHandler(.defer) // Vẽ lại màn hình chặn với trạng thái "Đã gửi yêu cầu".
        }
    }
}
