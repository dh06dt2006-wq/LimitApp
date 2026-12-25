import ActivityKit
import SwiftUI
import WidgetKit

@main
struct LimitAppWidgets: WidgetBundle {
    var body: some Widget { LendLiveActivity() }
}

/// Đếm ngược trên màn hình khóa và Dynamic Island.
struct LendLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LendActivityAttributes.self) { context in
            VStack(spacing: 10) {
                HStack {
                    Label(context.attributes.name, systemImage: context.attributes.symbol).font(.headline)
                    Spacer()
                    Countdown(context: context).font(.title2.bold())
                }
                if !context.isStale {
                    ProgressView(
                        timerInterval: context.attributes.startDate...context.state.endDate,
                        countsDown: true, label: {}, currentValueLabel: {}
                    )
                    .tint(.indigo)
                }
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.name, systemImage: context.attributes.symbol)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Countdown(context: context).font(.title3.bold())
                }
            } compactLeading: {
                Image(systemName: context.isStale ? "lock.fill" : context.attributes.symbol)
            } compactTrailing: {
                Countdown(context: context).frame(maxWidth: 52)
            } minimal: {
                Image(systemName: context.isStale ? "lock.fill" : "hourglass")
            }
        }
    }
}

private struct Countdown: View {
    let context: ActivityViewContext<LendActivityAttributes>

    var body: some View {
        // Hệ thống tự đánh dấu "stale" lúc hết giờ, không cần app chạy.
        if context.isStale {
            Text("Hết giờ").foregroundStyle(.red)
        } else {
            Text(timerInterval: context.attributes.startDate...context.state.endDate, countsDown: true)
                .monospacedDigit()
                .multilineTextAlignment(.trailing)
        }
    }
}
