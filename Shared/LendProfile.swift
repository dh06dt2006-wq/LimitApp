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

    /// Không chọn app nào vẫn hữu ích: iOS không cho khóa Điện thoại, nên người mượn vẫn gọi được.
    var isCallOnly: Bool { selection.applicationTokens.isEmpty }

    var summary: String {
        let apps = isCallOnly ? "Chỉ gọi điện" : "\(selection.applicationTokens.count) app"
        return "\(minutes) phút · \(apps)"
    }

    /// Có sẵn để dùng được ngay lần đầu mà không phải thiết lập. ID cố định vì được đọc từ nhiều tiến trình.
    static let callOnly = LendProfile(
        id: UUID(uuidString: "5B0C8B1E-6A0F-4C57-9B1B-0F2B6E1D7A01")!,
        name: "Gọi nhờ", symbol: "phone.fill", minutes: 5
    )

    static var templates: [LendProfile] {
        [
            LendProfile(name: "Cho con xem", symbol: "figure.and.child.holdinghands", minutes: 30, filtersAdultWeb: true),
            LendProfile(name: "Bạn mượn", symbol: "person.2.fill", minutes: 15),
            LendProfile(name: "Chơi game", symbol: "gamecontroller.fill", minutes: 20),
        ]
    }
}
