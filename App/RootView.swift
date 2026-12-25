import SwiftUI

struct RootView: View {
    @Environment(LendModel.self) private var model

    var body: some View {
        Group {
            if let session = model.session {
                SessionView(session: session)
            } else if model.isAuthorized {
                HomeView()
            } else {
                PermissionView()
            }
        }
        .animation(.default, value: model.session?.id)
        .sensoryFeedback(.success, trigger: model.session?.id)
        .alert(
            "Không thực hiện được",
            isPresented: Binding(get: { model.errorMessage != nil }, set: { if !$0 { model.errorMessage = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.errorMessage ?? "")
        }
    }
}

private struct PermissionView: View {
    @Environment(LendModel.self) private var model

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                Image(systemName: "person.2.badge.key.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                Text("Cho mượn máy mà không lo").font(.largeTitle.bold())
                step("hand.tap.fill", "Chọn kịch bản", "Người mượn được dùng app nào, trong bao lâu.")
                step("iphone.gen3", "Đưa máy", "Các app khác bị khóa ngay.")
                step("faceid", "Lấy lại máy", "Hết giờ, mọi app được chọn cũng khóa. Chỉ bạn mở lại được.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button { Task { await model.requestAuthorization() } } label: {
                    Text("Cấp quyền để bắt đầu").bold().frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                Text("iOS sẽ hỏi quyền Thời gian sử dụng và thông báo.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.bar)
        }
    }

    private func step(_ symbol: String, _ title: LocalizedStringKey, _ detail: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: symbol).font(.title2).foregroundStyle(.tint).frame(width: 36)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
