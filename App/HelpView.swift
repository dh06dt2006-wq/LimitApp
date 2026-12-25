import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                tip("Trước khi đưa máy cho người lạ", "exclamationmark.shield.fill",
                    "Người mượn vẫn mở được Cài đặt và có thể tắt quyền của LimitApp ở đó; app chỉ báo lại được cho bạn. Hãy bật Truy cập được hướng dẫn để họ không rời khỏi app đang dùng. Bạn cũng nên đóng các app riêng tư trong màn hình đa nhiệm và ẩn nội dung xem trước của thông báo.")
                tip("Bắt đầu khi đang ở app khác", "hand.tap.fill",
                    "Vào Cài đặt > Trợ năng > Cảm ứng > Chạm mặt sau, hoặc Cài đặt > Nút tác vụ, rồi chọn phím tắt “Cho mượn máy”. Trong app Phím tắt, bạn có thể tạo riêng phím tắt cho từng kịch bản.")
                tip("Khóa thêm Tin nhắn và app hệ thống", "message.fill",
                    "iOS luôn cho phép một số app. Vào Cài đặt > Thời gian sử dụng > Luôn được phép và bỏ những app bạn không muốn, ví dụ Tin nhắn. Điện thoại và Cài đặt không khóa được.")
                tip("Giữ cứng trên một app", "lock.iphone",
                    "Dùng thêm Truy cập được hướng dẫn của iOS: bật trong Cài đặt > Trợ năng, mở app cần cho mượn rồi bấm nút sườn 3 lần. Người mượn sẽ không thoát ra màn hình chính được.")
                tip("App được phép vẫn bị khóa", "exclamationmark.triangle.fill",
                    "Nếu bạn dùng app quản lý thời gian khác, hai app có thể chặn chồng lên nhau. Hãy tạm tắt quyền Thời gian sử dụng của app kia trong Cài đặt.")
            }
            .navigationTitle("Hướng dẫn")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Đóng") { dismiss() } }
            }
        }
    }

    private func tip(_ title: LocalizedStringKey, _ symbol: String, _ detail: LocalizedStringKey) -> some View {
        Section {
            Label(title, systemImage: symbol).font(.headline)
            Text(detail)
        }
    }
}
