import AppIntents

/// Cho phép gán vào Nút tác vụ, Chạm mặt sau hoặc Siri để đưa máy ngay khi đang ở trong app khác.
struct StartLendingIntent: AppIntent {
    static let title: LocalizedStringResource = "Cho mượn máy"
    static let description = IntentDescription("Bắt đầu phiên cho mượn với app và thời gian đã chọn lần trước.")

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let preset = LendStore.preset
        do {
            try LendStarter.start(preset)
        } catch {
            return .result(dialog: "\(error.localizedDescription)")
        }
        return .result(dialog: "Đã bắt đầu cho mượn \(preset.minutes) phút.")
    }
}

struct LimitAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartLendingIntent(),
            phrases: ["Cho mượn máy bằng \(.applicationName)"],
            shortTitle: "Cho mượn máy",
            systemImageName: "person.2.fill"
        )
    }
}
