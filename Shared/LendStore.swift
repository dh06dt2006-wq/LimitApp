import Foundation

struct LendSession: Codable {
    let id: UUID
    /// Bản sao tại lúc bắt đầu, để sửa hay xóa kịch bản không ảnh hưởng phiên đang chạy.
    let profile: LendProfile
    let startDate: Date
    var endDate: Date
    /// Đổi mỗi lần cho thêm giờ, để bỏ qua tín hiệu từ lịch cũ.
    var scheduleID = UUID()
    var markedExpired = false
    var extensionCount = 0

    var activityName: String { "lend.\(scheduleID.uuidString)" }

    func phase(at now: Date = .now) -> LendPhase {
        LendPhase(now: now, end: endDate, markedExpired: markedExpired)
    }
}

struct LendRecord: Codable, Identifiable {
    let id: UUID
    let name: String
    let symbol: String
    let startDate: Date
    let finishDate: Date
    let ranOut: Bool
    let extensionCount: Int
}

/// Dữ liệu dùng chung giữa app và các extension qua App Group.
enum LendStore {
    private static let maxRecords = 100

    private static let defaults: UserDefaults = {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String,
              let defaults = UserDefaults(suiteName: group)
        else { fatalError("Thiếu hoặc sai AppGroupID trong Info.plist") }
        return defaults
    }()

    static var session: LendSession? {
        get { read("session") }
        set { write(newValue, "session") }
    }

    static var profiles: [LendProfile] {
        get { read("profiles") ?? [.callOnly] }
        set { write(newValue, "profiles") }
    }

    static var lastProfileID: UUID? {
        get { read("lastProfileID") }
        set { write(newValue, "lastProfileID") }
    }

    /// Kịch bản dùng khi chạy phím tắt mà không chỉ rõ.
    static var defaultProfile: LendProfile? {
        let all = profiles
        return all.first { $0.id == lastProfileID } ?? all.first
    }

    static var history: [LendRecord] {
        get { read("history") ?? [] }
        set { write(Array(newValue.prefix(maxRecords)), "history") }
    }

    /// Người mượn đã bấm "Xin thêm giờ" trên màn hình chặn.
    static var moreTimeRequested: Bool {
        get { defaults.bool(forKey: "moreTimeRequested") }
        set { defaults.set(newValue, forKey: "moreTimeRequested") }
    }

    private static func read<T: Decodable>(_ key: String) -> T? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }

    private static func write<T: Encodable>(_ value: T?, _ key: String) {
        guard let value else { return defaults.removeObject(forKey: key) }
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}
