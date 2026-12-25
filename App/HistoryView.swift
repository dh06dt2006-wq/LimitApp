import SwiftUI

struct HistoryView: View {
    @Environment(LendModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(model.history) { record in
                HStack(spacing: 14) {
                    ProfileIcon(symbol: record.symbol)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(record.name).font(.headline)
                        Text(record.startDate.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline).foregroundStyle(.secondary)
                        Text(detail(record)).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            .overlay {
                if model.history.isEmpty {
                    ContentUnavailableView("Chưa có lần cho mượn nào", systemImage: "clock.arrow.circlepath")
                }
            }
            .navigationTitle("Lịch sử")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Đóng") { dismiss() } }
                ToolbarItem(placement: .destructiveAction) {
                    Button("Xóa hết", role: .destructive) { model.clearHistory() }.disabled(model.history.isEmpty)
                }
            }
        }
    }

    private func detail(_ record: LendRecord) -> String {
        let minutes = max(1, Int((record.finishDate.timeIntervalSince(record.startDate) / 60).rounded()))
        var parts = [String(localized: "\(minutes) phút"), record.ranOut ? String(localized: "Hết giờ") : String(localized: "Trả sớm")]
        if record.extensionCount > 0 { parts.append(String(localized: "Thêm giờ \(record.extensionCount) lần")) }
        if record.limitsRemoved { parts.append(String(localized: "⚠️ Quyền khóa bị tắt")) }
        return parts.joined(separator: " · ")
    }
}
