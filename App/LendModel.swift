import FamilyControls
import Observation
import UserNotifications

@MainActor
@Observable
final class LendModel {
    private(set) var profiles: [LendProfile] = []
    private(set) var history: [LendRecord] = []
    private(set) var session: LendSession?
    private(set) var moreTimeRequested = false
    private(set) var isAuthorized = false
    /// Bảng chủ máy tự đóng sau khoảng này nếu không chọn gì.
    static let ownerUnlockDuration = Duration.seconds(30)
    /// Chủ máy vừa xác thực, đang được phép cho thêm giờ hoặc kết thúc.
    var isOwnerUnlocked = false
    var errorMessage: String?

    init() {
        #if DEBUG
        if let screen = DemoScreen.current {
            loadDemo(screen)
            return
        }
        #endif
        refresh()
    }

    /// Phiên có thể được bắt đầu từ Phím tắt hoặc hết giờ trong extension, nên luôn đọc lại.
    func refresh() {
        #if DEBUG
        if DemoScreen.current != nil { return }
        #endif
        LendController.expireIfOverdue()
        LendController.recordRevokedAccess()
        session = LendStore.session
        profiles = LendStore.profiles
        history = LendStore.history
        moreTimeRequested = LendStore.moreTimeRequested
        isAuthorized = LendController.isAuthorized
    }

    func requestAuthorization() async {
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            errorMessage = String(localized: "Không cấp được quyền: \(error.localizedDescription)")
        }
        refresh()
    }

    // MARK: Kịch bản

    func save(_ profile: LendProfile) {
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
        } else {
            profiles.append(profile)
        }
        persistProfiles()
    }

    func delete(_ profile: LendProfile) {
        profiles.removeAll { $0.id == profile.id }
        persistProfiles()
    }

    private func persistProfiles() {
        LendStore.profiles = profiles
        LimitAppShortcuts.updateAppShortcutParameters()
    }

    // MARK: Phiên cho mượn

    func start(_ profile: LendProfile) async {
        #if FREE_PREVIEW
        // Bản thử bỏ qua màn hình xin quyền, nên hỏi quyền thông báo ở đây.
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        #endif
        await perform { try await LendCoordinator.start(profile) }
    }

    func unlockOwner() async {
        isOwnerUnlocked = await OwnerAuth.confirm(String(localized: "Xác nhận chủ máy"))
    }

    func extend(minutes: Int) async {
        guard isOwnerUnlocked else { return }
        isOwnerUnlocked = false
        await perform { try await LendCoordinator.extend(minutes: minutes) }
    }

    func end() async {
        guard isOwnerUnlocked else { return }
        isOwnerUnlocked = false
        await perform { await LendCoordinator.end() }
    }

    func clearHistory() {
        LendStore.history = []
        refresh()
    }

    private func perform(_ action: () async throws -> Void) async {
        do { try await action() } catch { errorMessage = error.localizedDescription }
        refresh()
    }
}

#if DEBUG
/// Dữ liệu mẫu để chụp màn hình trên simulator, nơi không có quyền Thời gian sử dụng.
/// Chỉ có trong bản Debug. Bật bằng biến môi trường LIMITAPP_DEMO.
enum DemoScreen: String {
    case permission, home, start, edit, active, expired, owner, history, tampered, help

    static let current = ProcessInfo.processInfo.environment["LIMITAPP_DEMO"].flatMap(DemoScreen.init)
}

extension LendModel {
    private func loadDemo(_ screen: DemoScreen) {
        isAuthorized = screen != .permission
        profiles = Array(LendProfile.templates.prefix(3))
        history = [
            LendRecord(id: UUID(), name: String(localized: "Cho con xem"), symbol: "figure.and.child.holdinghands",
                       startDate: .now - 9000, finishDate: .now - 6300, ranOut: true, extensionCount: 1, limitsRemoved: false),
            LendRecord(id: UUID(), name: String(localized: "Gọi nhờ"), symbol: "phone.fill",
                       startDate: .now - 90000, finishDate: .now - 89820, ranOut: false, extensionCount: 0, limitsRemoved: false),
        ]
        switch screen {
        case .active, .owner:
            session = LendSession(id: UUID(), profile: profiles[0], startDate: .now - 600, endDate: .now + 1200)
            isOwnerUnlocked = screen == .owner
        case .expired:
            session = LendSession(id: UUID(), profile: profiles[0], startDate: .now - 1800, endDate: .now)
            moreTimeRequested = true
        case .tampered:
            session = LendSession(
                id: UUID(), profile: profiles[0], startDate: .now - 600, endDate: .now + 1200, limitsRemoved: true
            )
        default: break
        }
    }
}
#endif
