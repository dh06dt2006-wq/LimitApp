import SwiftUI

struct HomeView: View {
    @Environment(LendModel.self) private var model
    @State private var starting: LendProfile?
    @State private var editing: LendProfile?
    @State private var isShowingHistory = false
    @State private var isShowingHelp = false

    private var suggestions: [LendProfile] {
        LendProfile.templates.filter { template in !model.profiles.contains { $0.id == template.id || $0.name == template.name } }
    }

    var body: some View {
        NavigationStack {
            List {
                #if FREE_PREVIEW
                FreePreviewNotice()
                #endif
                Section {
                    ForEach(model.profiles) { profile in
                        ProfileRow(
                            profile: profile,
                            onOpen: { if profile.needsApps { editing = profile } else { starting = profile } },
                            onStart: { Task { await model.start(profile) } }
                        )
                        .swipeActions {
                            Button("Xóa", role: .destructive) { model.delete(profile) }
                            Button("Sửa") { editing = profile }.tint(.indigo)
                        }
                        .contextMenu {
                            Button("Sửa", systemImage: "pencil") { editing = profile }
                            Button("Xóa", systemImage: "trash", role: .destructive) { model.delete(profile) }
                        }
                    }
                    Button("Tạo kịch bản mới", systemImage: "plus") { editing = LendProfile() }
                } header: {
                    Text("Ai mượn máy?")
                } footer: {
                    Text("Bấm ▶ để bắt đầu ngay, hoặc chạm vào kịch bản để đổi thời gian trước.")
                }

                if !suggestions.isEmpty {
                    Section("Gợi ý") {
                        ForEach(suggestions, id: \.name) { template in
                            Button { editing = template } label: {
                                Label("\(template.name) · \(template.minutes) phút", systemImage: template.symbol)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Cho mượn máy")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Lịch sử", systemImage: "clock.arrow.circlepath") { isShowingHistory = true }
                    Button("Hướng dẫn", systemImage: "questionmark.circle") { isShowingHelp = true }
                }
            }
            .sheet(item: $starting) { StartSheet(profile: $0) }
            .sheet(item: $editing) { ProfileEditor(profile: $0) }
            .sheet(isPresented: $isShowingHistory) { HistoryView() }
            .sheet(isPresented: $isShowingHelp) { HelpView() }
        }
        #if DEBUG
        .task {
            switch DemoScreen.current {
            case .start: starting = model.profiles[0]
            case .edit: editing = model.profiles[1]
            case .history: isShowingHistory = true
            case .help: isShowingHelp = true
            default: break
            }
        }
        #endif
    }
}

private struct ProfileRow: View {
    let profile: LendProfile
    let onOpen: () -> Void
    let onStart: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onOpen) {
                HStack(spacing: 14) {
                    ProfileIcon(symbol: profile.symbol)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(profile.name).font(.headline).foregroundStyle(Color.primary)
                        Text(profile.summary).font(.subheadline)
                            .foregroundStyle(profile.needsApps ? Color.orange : Color.secondary)
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(.rect)
            }
            .accessibilityHint(profile.needsApps ? "Chọn app được dùng" : "Đổi thời gian trước khi bắt đầu")

            if profile.needsApps {
                Button("Chọn app", action: onOpen)
                    .fontWeight(.semibold)
                    .fixedSize()
                    .accessibilityLabel("Chọn app cho \(profile.name)")
            } else {
                Button(action: onStart) {
                    Image(systemName: "play.circle.fill").font(.system(size: 40))
                }
                .accessibilityLabel("Bắt đầu ngay: \(profile.name), \(profile.summary)")
            }
        }
        .buttonStyle(.borderless)
        .padding(.vertical, 6)
    }
}

struct ProfileIcon: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.title3)
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .background(.indigo.gradient, in: .rect(cornerRadius: 12))
            .accessibilityHidden(true)
    }
}
