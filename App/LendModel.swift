import FamilyControls
import Observation
import UserNotifications

@MainActor
@Observable
final class LendModel {
    var preset = LendStore.preset {
        didSet { LendStore.preset = preset }
    }
    var errorMessage: String?
    private(set) var session: LendSession?
    private(set) var isAuthorized = false

    init() { refresh() }

    /// Phiên có thể được bắt đầu từ Phím tắt hoặc hết giờ trong extension, nên luôn đọc lại.
    func refresh() {
        LendController.expireIfOverdue()
        session = LendStore.session
        isAuthorized = AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            errorMessage = "Không cấp được quyền: \(error.localizedDescription)"
        }
        refresh()
    }

    func start() {
        do {
            try LendStarter.start(preset)
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
    }

    func end() async {
        guard await OwnerAuth.confirm("Kết thúc phiên cho mượn") else { return }
        LendStarter.end()
        refresh()
    }
}
