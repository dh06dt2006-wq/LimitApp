import DeviceActivity
import FamilyControls
import Foundation
import ManagedSettings

enum LendError: LocalizedError {
    case notAuthorized, noAppSelected, tooManyApps, alreadyLending, invalidDuration

    var errorDescription: String? {
        switch self {
        case .notAuthorized: "Chưa có quyền Thời gian sử dụng. Hãy mở LimitApp và cấp quyền."
        case .noAppSelected: "Hãy chọn ít nhất một app được phép dùng."
        case .tooManyApps: "Chỉ chọn được tối đa \(LendController.maxAllowedApps) app."
        case .alreadyLending: "Đang có phiên cho mượn. Chủ máy cần kết thúc phiên đó trước."
        case .invalidDuration: "Thời gian cho mượn không hợp lệ."
        }
    }
}

/// Bắt đầu, khóa và kết thúc phiên cho mượn. Dùng được từ app lẫn extension.
enum LendController {
    static let maxAllowedApps = 50

    private static let settings = ManagedSettingsStore(named: .init("lend"))

    static func start(_ preset: LendPreset) throws {
        // Phiên đã hết giờ cũng bị chặn: nếu không, người mượn có thể tự gia hạn qua Phím tắt.
        guard LendStore.session == nil else { throw LendError.alreadyLending }
        guard AuthorizationCenter.shared.authorizationStatus == .approved else { throw LendError.notAuthorized }
        let apps = preset.selection.applicationTokens
        guard !apps.isEmpty else { throw LendError.noAppSelected }
        guard apps.count <= maxAllowedApps else { throw LendError.tooManyApps }
        guard LendTiming.allowedMinutes.contains(preset.minutes) else { throw LendError.invalidDuration }

        let start = Date.now
        let timing = LendTiming(start: start, minutes: preset.minutes)
        let session = LendSession(id: UUID(), startDate: start, endDate: timing.sessionEnd)
        LendStore.session = session

        do {
            try DeviceActivityCenter().startMonitoring(
                DeviceActivityName(session.activityName),
                during: DeviceActivitySchedule(
                    intervalStart: components(start),
                    intervalEnd: components(timing.intervalEnd),
                    repeats: false,
                    warningTime: timing.warningMinutes.map { DateComponents(minute: $0) }
                )
            )
        } catch {
            LendStore.session = nil
            throw error
        }

        settings.application.denyAppRemoval = true
        settings.dateAndTime.requireAutomaticDateAndTime = true
        settings.shield.applicationCategories = .all(except: apps)
        // Không chặn web trong lúc mượn, để web nhúng trong app được phép vẫn chạy.
        // Trình duyệt vẫn bị chặn như mọi app khác nếu không được chọn.
    }

    /// Hết giờ: chặn luôn cả những app được phép.
    static func expire() {
        guard var session = LendStore.session else { return }
        session.markedExpired = true
        LendStore.session = session
        settings.shield.applicationCategories = .all()
        settings.shield.webDomainCategories = .all()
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

    /// Phải xác thực chủ máy trước khi gọi.
    static func end() {
        // Xóa phiên trước: dừng theo dõi có thể kích hoạt intervalDidEnd trong extension.
        LendStore.session = nil
        DeviceActivityCenter().stopMonitoring()
        settings.clearAllSettings()
    }

    private static func components(_ date: Date) -> DateComponents {
        Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
    }
}
