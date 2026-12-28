import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                guidedAccess
                tip("Trước khi đưa máy cho người lạ", "exclamationmark.shield.fill",
                    "Người mượn vẫn mở được Cài đặt và có thể tắt quyền của LimitApp ở đó; app chỉ báo lại được cho bạn. Hãy bật Truy cập được hướng dẫn để họ không rời khỏi app đang dùng. Bạn cũng nên đóng các app riêng tư trong màn hình đa nhiệm và ẩn nội dung xem trước của thông báo.")
                tip("Bắt đầu khi đang ở app khác", "hand.tap.fill",
                    "Vào Cài đặt > Trợ năng > Cảm ứng > Chạm mặt sau, hoặc Cài đặt > Nút tác vụ, rồi chọn phím tắt “Cho mượn máy”. Trong app Phím tắt, bạn có thể tạo riêng phím tắt cho từng kịch bản.")
                tip("Khóa thêm Tin nhắn và app hệ thống", "message.fill",
                    "iOS luôn cho phép một số app. Vào Cài đặt > Thời gian sử dụng > Luôn được phép và bỏ những app bạn không muốn, ví dụ Tin nhắn. Điện thoại và Cài đặt không khóa được.")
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

    /// Có sẵn trong iOS và miễn phí. App không tự bật được, nên chỉ hướng dẫn.
    private var guidedAccess: some View {
        Section {
            Label("Chỉ cho xem một app, không cho bấm", systemImage: "lock.iphone").font(.headline)
            steps("Cài một lần", [
                "Vào Cài đặt > Trợ năng > Truy cập được hướng dẫn và bật lên.",
                "Trong Cài đặt mật mã, đặt mật mã khác với mật mã iPhone. Bật Face ID nếu muốn.",
            ])
            steps("Mỗi lần cho mượn", [
                "Mở app và để sẵn màn hình muốn cho xem.",
                "Bấm nút sườn 3 lần (iPhone có nút Home thì bấm nút Home).",
                "Bấm Tùy chọn. Tắt Cảm ứng để không bấm hay vuốt được, bật Giới hạn thời gian nếu cần.",
                "Bấm Bắt đầu, rồi đưa máy.",
            ])
            steps("Lấy lại máy", [
                "Bấm nút đó 3 lần, nhập mật mã Truy cập được hướng dẫn, rồi bấm Kết thúc.",
            ])
        } footer: {
            Text("Hãy tự thử một lần trước để nhớ mật mã và cách thoát. Nên bật Không làm phiền để tránh hiện thông báo riêng tư.")
        }
    }

    private func steps(_ title: LocalizedStringKey, _ items: [LocalizedStringKey]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.subheadline.bold())
            ForEach(items.indices, id: \.self) { index in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(verbatim: "\(index + 1).").monospacedDigit().foregroundStyle(.secondary)
                    Text(items[index])
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.vertical, 4)
    }

    private func tip(_ title: LocalizedStringKey, _ symbol: String, _ detail: LocalizedStringKey) -> some View {
        Section {
            Label(title, systemImage: symbol).font(.headline)
            Text(detail)
        }
    }
}
