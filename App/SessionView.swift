import FamilyControls
import SwiftUI

/// Màn hình duy nhất người mượn thấy khi mở LimitApp trong phiên.
struct SessionView: View {
    @Environment(LendModel.self) private var model
    let session: LendSession

    var body: some View {
        @Bindable var model = model
        let expired = session.phase() == .expired
        ScrollView {
            VStack(spacing: 28) {
                Label(session.profile.name, systemImage: session.profile.symbol)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                if session.limitsRemoved {
                    Label(
                        "Quyền Thời gian sử dụng đã bị tắt trong lúc mượn. Các app không còn bị khóa.",
                        systemImage: "exclamationmark.shield.fill"
                    )
                    .foregroundStyle(.red)
                    .padding()
                    .background(.red.opacity(0.1), in: .rect(cornerRadius: 16))
                }
                if expired { expiredContent } else { activeContent }
            }
            .frame(maxWidth: .infinity)
            .padding(24)
        }
        .safeAreaInset(edge: .bottom) {
            Button { Task { await model.unlockOwner() } } label: {
                Label("Tôi là chủ máy", systemImage: "faceid").bold().frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding()
        }
        .sheet(isPresented: $model.isOwnerUnlocked) { OwnerSheet(expired: expired) }
        .task(id: session.endDate) {
            // Cập nhật màn hình đúng lúc hết giờ nếu app đang mở.
            let remaining = session.endDate.timeIntervalSinceNow
            if remaining > 0 { try? await Task.sleep(for: .seconds(remaining)) }
            if !Task.isCancelled { model.refresh() }
        }
    }

    @ViewBuilder private var activeContent: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let total = session.endDate.timeIntervalSince(session.startDate)
            let remaining = max(0, session.endDate.timeIntervalSince(context.date))
            ZStack {
                Circle().stroke(Color(.tertiarySystemFill), lineWidth: 16)
                Circle()
                    .trim(from: 0, to: remaining / total)
                    .stroke(remaining <= 60 ? Color.orange : Color.indigo,
                            style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 4) {
                    Text(timerInterval: session.startDate...session.endDate, countsDown: true)
                        .font(.system(size: 48, weight: .semibold, design: .rounded).monospacedDigit())
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    Text("đến \(session.endDate.formatted(date: .omitted, time: .shortened))")
                        .foregroundStyle(.secondary)
                }
                .padding(32)
            }
            .frame(width: 240, height: 240)
        }
        // Khi khóa đã mất hiệu lực, không được nói là các app đang bị khóa.
        if !session.limitsRemoved {
            #if !FREE_PREVIEW
            Text("Đưa máy được rồi. Về màn hình chính để mở app được phép.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            #endif
            VStack(alignment: .leading, spacing: 12) {
                Text("Được dùng").font(.headline)
                AllowedApps(profile: session.profile)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 16))
        }
    }

    @ViewBuilder private var expiredContent: some View {
        #if FREE_PREVIEW
        FreePreviewNotice()
        #endif
        Image(systemName: "hourglass.bottomhalf.filled")
            .font(.system(size: 80))
            .foregroundStyle(.tint)
            .padding(.top, 60)
        Text("Hết giờ mượn máy").font(.largeTitle.bold()).multilineTextAlignment(.center)
        Text(model.moreTimeRequested
            ? "Người mượn xin thêm giờ. Chủ máy xác nhận bên dưới."
            : "Cảm ơn bạn. Vui lòng trả máy lại cho chủ máy.")
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
    }
}

/// Chỉ hiện sau khi xác thực. Mỗi lần xác thực chỉ làm được một việc.
private struct OwnerSheet: View {
    @Environment(LendModel.self) private var model
    let expired: Bool

    var body: some View {
        VStack(spacing: 20) {
            Text(expired ? "Cho dùng tiếp?" : "Cho thêm giờ?").font(.title2.bold())
            HStack(spacing: 12) {
                ForEach([5, 15, 30], id: \.self) { minutes in
                    Button { Task { await model.extend(minutes: minutes) } } label: {
                        Text("+\(minutes) phút").bold().frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.bordered)
                }
            }
            Button { Task { await model.end() } } label: {
                Text("Kết thúc và mở khóa máy").bold().frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(24)
        .presentationDetents([.height(250), .medium])
        .presentationDragIndicator(.visible)
        .task {
            // Chủ máy có thể đưa máy đi mà quên đóng bảng này.
            try? await Task.sleep(for: LendModel.ownerUnlockDuration)
            if !Task.isCancelled { model.isOwnerUnlocked = false }
        }
    }
}
