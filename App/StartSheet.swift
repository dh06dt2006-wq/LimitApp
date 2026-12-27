import FamilyControls
import SwiftUI

/// Đổi thời gian cho riêng lần này rồi bắt đầu. Không sửa kịch bản đã lưu.
struct StartSheet: View {
    @Environment(LendModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State var profile: LendProfile

    var body: some View {
        NavigationStack {
            Form {
                Section("Trong bao lâu?") { DurationPicker(minutes: $profile.minutes) }
                Section("Được dùng") { AllowedApps(profile: profile) }
            }
            .navigationTitle(profile.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Đóng") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                    Task { await model.start(profile) }
                } label: {
                    Text("Bắt đầu \(profile.minutes) phút").bold().frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding()
                .background(.bar)
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct DurationPicker: View {
    @Binding var minutes: Int

    private let presets = [5, 10, 15, 30, 45, 60]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(), count: 3)) {
            ForEach(presets, id: \.self) { value in
                let isSelected = value == minutes
                Button { minutes = value } label: {
                    Text("\(value) phút")
                        .fontWeight(isSelected ? .bold : .regular)
                        .foregroundStyle(isSelected ? Color.white : Color.primary)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(isSelected ? Color.indigo : Color(.tertiarySystemFill), in: .rect(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.vertical, 4)
        .sensoryFeedback(.selection, trigger: minutes)

        Stepper(value: $minutes, in: 5...240, step: 5) {
            // Cập nhật theo phút, để giờ hiện ra không bị cũ khi để màn hình mở lâu.
            TimelineView(.everyMinute) { context in
                let end = max(context.date, .now).addingTimeInterval(TimeInterval(minutes * 60))
                Text("\(minutes) phút, đến \(end.formatted(date: .omitted, time: .shortened))")
            }
        }
    }
}

struct AllowedApps: View {
    let profile: LendProfile

    var body: some View {
        #if FREE_PREVIEW
        FreePreviewNotice()
        #else
        if profile.isCallOnly {
            Label("Chỉ gọi điện, mọi app khác bị khóa", systemImage: "phone.fill")
        } else if profile.needsApps {
            Label("Chưa chọn app", systemImage: "exclamationmark.circle.fill").foregroundStyle(.orange)
        } else {
            ForEach(Array(profile.selection.applicationTokens), id: \.self) { Label($0) }
        }
        #endif
    }
}

#if FREE_PREVIEW
/// Bản thử không khóa app, phải nói rõ để không ai đưa máy đi vì tưởng đã khóa.
struct FreePreviewNotice: View {
    var body: some View {
        Label("Bản thử miễn phí: không khóa app nào", systemImage: "exclamationmark.triangle.fill")
            .foregroundStyle(.orange)
    }
}
#endif
