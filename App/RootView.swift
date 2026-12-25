import SwiftUI

struct RootView: View {
    @Environment(LendModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Group {
            if let session = model.session {
                SessionView(session: session)
            } else if model.isAuthorized {
                SetupView()
            } else {
                PermissionView()
            }
        }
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
        ContentUnavailableView {
            Label("Cho mượn máy an toàn", systemImage: "person.2.badge.key.fill")
        } description: {
            Text("LimitApp cần quyền Thời gian sử dụng để khóa các app khác khi bạn cho mượn máy.")
        } actions: {
            Button("Cấp quyền") { Task { await model.requestAuthorization() } }
                .buttonStyle(.borderedProminent)
        }
    }
}

private struct SessionView: View {
    @Environment(LendModel.self) private var model
    let session: LendSession

    var body: some View {
        let expired = session.phase() == .expired
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: expired ? "lock.fill" : "hourglass")
                .font(.system(size: 64))
                .foregroundStyle(expired ? .red : .blue)
            Text(expired ? "Hết giờ mượn máy" : "Đang cho mượn")
                .font(.title.bold())
            if expired {
                Text("Các app đã bị khóa. Vui lòng trả máy lại cho chủ máy.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            } else {
                Text(timerInterval: session.startDate...session.endDate, countsDown: true)
                    .font(.system(size: 56, weight: .light).monospacedDigit())
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button {
                Task { await model.end() }
            } label: {
                Label("Chủ máy: kết thúc", systemImage: "faceid").frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .task(id: session.id) {
            // Cập nhật màn hình đúng lúc hết giờ nếu app đang mở.
            let remaining = session.endDate.timeIntervalSinceNow
            if remaining > 0 { try? await Task.sleep(for: .seconds(remaining)) }
            if !Task.isCancelled { model.refresh() }
        }
    }
}
