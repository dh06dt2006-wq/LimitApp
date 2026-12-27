import FamilyControls
import Foundation

/// Một kịch bản cho mượn: ai mượn, được dùng gì, trong bao lâu.
struct LendProfile: Codable, Identifiable, Equatable {
    var id = UUID()
    var name = ""
    var symbol = "person.fill"
    var minutes = 15
    // includeEntireCategory: chọn cả nhóm thì vẫn nhận được token của từng app,
    // vì danh sách ngoại lệ của shield chỉ nhận token app.
    var selection = FamilyActivitySelection(includeEntireCategory: true)
    var blocksPurchases = true
    var filtersAdultWeb = false

    /// "Gọi nhờ" không cần chọn app: iOS không cho khóa Điện thoại, nên người mượn vẫn gọi được.
    var isCallOnly: Bool { id == Self.callOnly.id && selection.applicationTokens.isEmpty }

    /// Quên chọn app: phải chọn xong mới bắt đầu được.
    var needsApps: Bool {
        #if FREE_PREVIEW
        return false // Bản thử không chọn được app.
        #else
        return selection.applicationTokens.isEmpty && !isCallOnly
        #endif
    }

    var summary: String {
        #if FREE_PREVIEW
        return String(localized: "\(minutes) phút")
        #else
        let count = selection.applicationTokens.count
        let apps = isCallOnly ? String(localized: "Chỉ gọi điện") : needsApps ? String(localized: "Chưa chọn app") : String(localized: "\(count) app")
        return String(localized: "\(minutes) phút · \(apps)")
        #endif
    }

    /// Có sẵn để dùng được ngay lần đầu mà không phải thiết lập. ID cố định vì được đọc từ nhiều tiến trình.
    static let callOnly = LendProfile(
        id: UUID(uuidString: "5B0C8B1E-6A0F-4C57-9B1B-0F2B6E1D7A01")!,
        name: String(localized: "Gọi nhờ"), symbol: "phone.fill", minutes: 5
    )

    static var templates: [LendProfile] {
        [
            callOnly, // Để lấy lại được nếu lỡ xóa.
            LendProfile(name: String(localized: "Cho con xem"), symbol: "figure.and.child.holdinghands", minutes: 30, filtersAdultWeb: true),
            LendProfile(name: String(localized: "Bạn mượn"), symbol: "person.2.fill", minutes: 15),
            LendProfile(name: String(localized: "Chơi game"), symbol: "gamecontroller.fill", minutes: 20),
        ]
    }
}
