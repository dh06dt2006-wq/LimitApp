import AppIntents

struct LendProfileEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Kịch bản"
    static let defaultQuery = LendProfileQuery()

    let id: UUID
    let name: String
    let symbol: String

    init(_ profile: LendProfile) {
        id = profile.id
        name = profile.name
        symbol = profile.symbol
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: symbol))
    }
}

struct LendProfileQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [LendProfileEntity] {
        LendStore.profiles.filter { identifiers.contains($0.id) }.map(LendProfileEntity.init)
    }

    func suggestedEntities() async throws -> [LendProfileEntity] {
        LendStore.profiles.map(LendProfileEntity.init)
    }
}

/// Cho phép gán vào Nút tác vụ, Chạm mặt sau hoặc Siri để đưa máy ngay khi đang ở trong app khác.
/// `LiveActivityIntent` để được phép hiện đếm ngược khi chạy ngầm.
struct StartLendingIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Cho mượn máy"
    static let description = IntentDescription("Bắt đầu cho mượn. Nếu không chọn kịch bản, dùng kịch bản gần nhất.")
    /// Không cho người lạ dùng Siri trên máy đang khóa để kích hoạt phiên.
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @Parameter(title: "Kịch bản")
    var profile: LendProfileEntity?

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        do {
            let chosen = profile.flatMap { entity in LendStore.profiles.first { $0.id == entity.id } }
            guard let target = chosen ?? LendStore.defaultProfile else { throw StartError.noProfile }
            try await LendCoordinator.start(target)
            return .result(dialog: "\(target.name): bắt đầu \(target.minutes) phút.")
        } catch {
            return .result(dialog: "\(error.localizedDescription)")
        }
    }
}

struct LimitAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartLendingIntent(),
            phrases: [
                "Cho mượn máy bằng \(.applicationName)",
                "\(.applicationName) cho mượn \(\.$profile)",
            ],
            shortTitle: "Cho mượn máy",
            systemImageName: "person.2.fill"
        )
    }
}
