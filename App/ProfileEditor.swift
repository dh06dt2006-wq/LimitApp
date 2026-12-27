import FamilyControls
import SwiftUI

struct ProfileEditor: View {
    @Environment(LendModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State var profile: LendProfile
    @State private var isPickingApps = false

    private let symbols = [
        "person.fill", "person.2.fill", "figure.and.child.holdinghands", "phone.fill", "gamecontroller.fill",
        "play.rectangle.fill", "camera.fill", "map.fill", "book.fill", "music.note",
    ]

    private var trimmedName: String { profile.name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var hasTooManyApps: Bool {
        profile.selection.applicationTokens.count > LendController.maxAllowedApps
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Tên") {
                    TextField("Ví dụ: Cho con xem", text: $profile.name)
                    LazyVGrid(columns: Array(repeating: GridItem(), count: 5), spacing: 12) {
                        ForEach(symbols, id: \.self) { symbol in
                            Button { profile.symbol = symbol } label: {
                                ProfileIcon(symbol: symbol).opacity(symbol == profile.symbol ? 1 : 0.35)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Biểu tượng \(symbol)")
                            .accessibilityAddTraits(symbol == profile.symbol ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section {
                    AllowedApps(profile: profile)
                    #if !FREE_PREVIEW
                    Button(profile.selection.applicationTokens.isEmpty ? "Chọn app được dùng" : "Thay đổi app") { isPickingApps = true }
                    #endif
                } header: {
                    Text("Được dùng")
                } footer: {
                    if hasTooManyApps {
                        Text("Chỉ chọn được tối đa \(LendController.maxAllowedApps) app.").foregroundStyle(.red)
                    } else if profile.needsApps {
                        Text("Cần chọn ít nhất một app thì mới bắt đầu được. Bạn vẫn có thể lưu và chọn sau.")
                    }
                }

                Section("Thời gian") { DurationPicker(minutes: $profile.minutes) }

                Section {
                    Toggle("Chặn mua hàng trong app", isOn: $profile.blocksPurchases)
                    Toggle("Lọc web người lớn", isOn: $profile.filtersAdultWeb)
                } header: {
                    Text("Bảo vệ thêm")
                }
            }
            .navigationTitle("Kịch bản")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Lưu") {
                        profile.name = trimmedName
                        model.save(profile)
                        dismiss()
                    }
                    .disabled(trimmedName.isEmpty || hasTooManyApps)
                }
            }
            .familyActivityPicker(isPresented: $isPickingApps, selection: $profile.selection)
        }
    }
}
