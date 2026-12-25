import FamilyControls
import SwiftUI

struct SetupView: View {
    @Environment(LendModel.self) private var model
    @State private var isPickingApps = false

    private let durations = [5, 10, 15, 30, 45, 60, 90, 120]

    var body: some View {
        @Bindable var model = model
        let apps = model.preset.selection.applicationTokens
        NavigationStack {
            Form {
                Section {
                    ForEach(Array(apps), id: \.self) { Label($0) }
                    Button(apps.isEmpty ? "Chọn app" : "Thay đổi") { isPickingApps = true }
                } header: {
                    Text("App được phép dùng")
                } footer: {
                    Text("Chọn một app nếu chỉ muốn cho dùng đúng app đó. Các app khác sẽ bị khóa.")
                }

                Section {
                    Picker("Thời gian", selection: $model.preset.minutes) {
                        ForEach(durations, id: \.self) { Text("\($0) phút").tag($0) }
                    }
                } footer: {
                    Text("Hết giờ, app đang dùng cũng bị khóa. Chỉ bạn mở lại được bằng Face ID hoặc mật mã.")
                }

                Section {
                    Button {
                        model.start()
                    } label: {
                        Text("Bắt đầu cho mượn").bold().frame(maxWidth: .infinity)
                    }
                    .disabled(apps.isEmpty)
                }

                Section("Mẹo") {
                    DisclosureGroup("Bắt đầu ngay khi đang ở app khác") {
                        Text("Vào Cài đặt > Trợ năng > Cảm ứng > Chạm mặt sau (hoặc Nút tác vụ), rồi chọn phím tắt “Cho mượn máy”. Phím tắt dùng danh sách app và thời gian đã chọn ở trên.")
                    }
                    DisclosureGroup("Vẫn mở được Tin nhắn, Điện thoại…?") {
                        Text("iOS luôn cho phép một số app hệ thống. Vào Cài đặt > Thời gian sử dụng > Luôn được phép và bỏ những app bạn không muốn, ví dụ Tin nhắn. Điện thoại và Cài đặt không khóa được.")
                    }
                    DisclosureGroup("Muốn giữ cứng trên một app") {
                        Text("Dùng thêm Truy cập được hướng dẫn của iOS: bật trong Cài đặt > Trợ năng, mở app cần cho mượn rồi bấm nút sườn 3 lần. Người mượn sẽ không thoát ra màn hình chính được, và bạn có thể đặt giới hạn thời gian trong phần Tùy chọn.")
                    }
                }
            }
            .navigationTitle("Cho mượn máy")
            .familyActivityPicker(isPresented: $isPickingApps, selection: $model.preset.selection)
        }
    }
}
