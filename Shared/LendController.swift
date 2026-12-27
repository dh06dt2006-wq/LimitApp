import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

enum LendError: LocalizedError {
    case notAuthorized, noAppSelected, tooManyApps, alreadyLending, invalidDuration, storageFailed

    var errorDescription: String? {
        switch self {
        case .notAuthorized: String(localized: "Chưa có quyền Thời gian sử dụng. Hãy mở LimitApp và cấp quyền.")
        case .noAppSelected: String(localized: "Kịch bản này chưa chọn app. Hãy mở LimitApp và chọn app được dùng.")
        case .tooManyApps: String(localized: "Chỉ chọn được tối đa \(LendController.maxAllowedApps) app.")
        case .alreadyLending: String(localized: "Đang có phiên cho mượn. Chủ máy cần kết thúc phiên đó trước.")
        case .invalidDuration: String(localized: "Thời gian cho mượn không hợp lệ.")
        case .storageFailed: String(localized: "Không lưu được phiên cho mượn. Hãy mở lại LimitApp và thử lại.")
        }
    }
}

/// Bắt đầu, khóa, cho thêm giờ và kết thúc phiên cho mượn. Dùng được từ app lẫn extension.
enum LendController {
    static let maxAllowedApps = 50

    static var isAuthorized: Bool {
        #if FREE_PREVIEW
        return true
        #else
        return AuthorizationCenter.shared.authorizationStatus == .approved
        #endif
    }

    private static let settings = ManagedSettingsStore(named: .init("lend"))

    static func start(_ profile: LendProfile) throws {
        // Phiên đã hết giờ cũng bị chặn: nếu không, người mượn có thể tự gia hạn qua Phím tắt.
        guard LendStore.session == nil else { throw LendError.alreadyLending }
        guard isAuthorized else { throw LendError.notAuthorized }
        guard !profile.needsApps else { throw LendError.noAppSelected }
        guard profile.selection.applicationTokens.count <= maxAllowedApps else { throw LendError.tooManyApps }
        guard (1...LendTiming.maximumMinutes).contains(profile.minutes) else { throw LendError.invalidDuration }

        let now = Date.now
        let session = LendSession(
            id: UUID(), profile: profile, startDate: now,
            endDate: now.addingTimeInterval(TimeInterval(profile.minutes * 60))
        )
        try activate(session, replacing: nil)
        LendStore.lastProfileID = profile.id
    }

    /// Phải xác thực chủ máy trước khi gọi.
    static func extend(minutes: Int) throws {
        guard let current = LendStore.session else { return }
        var session = current
        session.endDate = LendTiming.extendedEnd(
            currentEnd: current.endDate, expired: current.phase() == .expired, now: .now, minutes: minutes
        )
        session.scheduleID = UUID()
        session.markedExpired = false
        session.extensionCount += 1
        try activate(session, replacing: current)
    }

    /// Hết giờ: chặn luôn cả những app được phép.
    static func expire() {
        guard var session = LendStore.session else { return }
        session.markedExpired = true
        LendStore.session = session
        #if !FREE_PREVIEW
        settings.shield.applicationCategories = .all()
        settings.shield.webDomainCategories = .all()
        #endif
    }

    /// Được gọi từ extension. Bỏ qua lịch của phiên cũ.
    static func scheduleDidFinish(activityName: String) {
        guard LendStore.session?.activityName == activityName else { return }
        expire()
    }

    /// Dự phòng khi hệ thống gọi extension trễ.
    static func expireIfOverdue() {
        guard let session = LendStore.session, !session.markedExpired, session.phase() == .expired else { return }
        expire()
    }

    /// Người mượn có thể tắt quyền trong Cài đặt, app không ngăn được nhưng phải báo cho chủ máy.
    static func recordRevokedAccess() {
        #if !FREE_PREVIEW
        guard AuthorizationCenter.shared.authorizationStatus == .denied,
              var session = LendStore.session, !session.limitsRemoved else { return }
        session.limitsRemoved = true
        LendStore.session = session
        #endif
    }

    /// Phải xác thực chủ máy trước khi gọi.
    static func end() {
        if let session = LendStore.session {
            let record = LendRecord(
                id: session.id, name: session.profile.name, symbol: session.profile.symbol,
                startDate: session.startDate, finishDate: min(.now, session.endDate),
                ranOut: session.phase() == .expired, extensionCount: session.extensionCount,
                limitsRemoved: session.limitsRemoved
            )
            LendStore.history = [record] + LendStore.history
        }
        // Xóa phiên trước: dừng theo dõi có thể kích hoạt intervalDidEnd trong extension.
        LendStore.session = nil
        LendStore.moreTimeRequested = false
        #if !FREE_PREVIEW
        DeviceActivityCenter().stopMonitoring()
        settings.clearAllSettings()
        #endif
    }

    /// Lưu phiên trước rồi mới đăng ký lịch, để extension luôn thấy đúng phiên khi được gọi.
    /// Nếu đăng ký thất bại, trạng thái cũ và các lớp chặn cũ vẫn nguyên vẹn.
    private static func activate(_ session: LendSession, replacing old: LendSession?) throws {
        LendStore.session = session
        // Không khóa máy khi phiên chưa thật sự được lưu: extension sẽ không biết lúc nào hết giờ.
        guard LendStore.session?.scheduleID == session.scheduleID else {
            LendStore.session = old
            throw LendError.storageFailed
        }
        #if !FREE_PREVIEW
        let now = Date.now
        let timing = LendTiming(now: now, end: session.endDate)
        do {
            try DeviceActivityCenter().startMonitoring(
                DeviceActivityName(session.activityName),
                during: DeviceActivitySchedule(
                    intervalStart: components(now),
                    intervalEnd: components(timing.intervalEnd),
                    repeats: false,
                    warningTime: timing.warningSeconds.map { DateComponents(minute: $0 / 60, second: $0 % 60) }
                )
            )
        } catch {
            LendStore.session = old
            throw error
        }
        if let old { DeviceActivityCenter().stopMonitoring([DeviceActivityName(old.activityName)]) }
        applyLimits(session.profile)
        #endif
        LendStore.moreTimeRequested = false
    }

    private static func applyLimits(_ profile: LendProfile) {
        settings.application.denyAppRemoval = true
        settings.application.denyAppInstallation = true
        // Cài đặt không khóa được, nên chặn những thay đổi có thể khiến chủ máy mất máy hoặc mất tài khoản.
        settings.passcode.lockPasscode = true
        settings.account.lockAccounts = true
        settings.cellular.lockCellularPlan = true
        settings.cellular.lockESIM = true
        // Siri đọc được tin nhắn, lịch và danh bạ mà không cần mở app.
        settings.siri.denySiri = true
        settings.dateAndTime.requireAutomaticDateAndTime = true
        settings.appStore.denyInAppPurchases = profile.blocksPurchases ? true : nil
        settings.webContent.blockedByFilter = profile.filtersAdultWeb ? .auto() : nil
        settings.shield.applicationCategories = .all(except: profile.selection.applicationTokens)
        // Không chặn web trong lúc mượn, để web nhúng trong app được phép vẫn chạy.
        // Trình duyệt vẫn bị chặn như mọi app khác nếu không được chọn.
        settings.shield.webDomainCategories = nil
    }

    private static func components(_ date: Date) -> DateComponents {
        Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
    }
}
