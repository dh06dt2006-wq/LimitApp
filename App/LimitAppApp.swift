import SwiftUI

@main
struct LimitAppApp: App {
    @State private var model = LendModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .tint(.indigo)
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { model.refresh() }
                    // Không để quyền chủ máy còn mở khi máy đã sang tay người khác.
                    if phase == .background { model.isOwnerUnlocked = false }
                }
        }
    }
}
