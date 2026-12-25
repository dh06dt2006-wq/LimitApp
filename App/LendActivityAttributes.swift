import ActivityKit
import Foundation

struct LendActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var endDate: Date
    }

    let name: String
    let symbol: String
    let startDate: Date
}
