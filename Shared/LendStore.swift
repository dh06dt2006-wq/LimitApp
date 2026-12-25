import FamilyControls
import Foundation

struct LendSession: Codable {
    let id: UUID
    let startDate: Date
    let endDate: Date
    var markedExpired = false

    var activityName: String { "lend.\(id.uuidString)" }

    func phase(at now: Date = .now) -> LendPhase {
        LendPhase(now: now, end: endDate, markedExpired: markedExpired)
    }
}

struct LendPreset: Codable {
    // includeEntireCategory: chọn cả nhóm thì vẫn nhận được token của từng app,
    // vì danh sách ngoại lệ của shield chỉ nhận token app.
    var selection = FamilyActivitySelection(includeEntireCategory: true)
    var minutes = 15
}

/// Dữ liệu dùng chung giữa app và các extension qua App Group.
enum LendStore {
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

    static var preset: LendPreset {
        get { read("preset") ?? LendPreset() }
        set { write(newValue, "preset") }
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
