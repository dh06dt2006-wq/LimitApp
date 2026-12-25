import DeviceActivity

/// Hệ thống chạy extension này khi hết giờ, kể cả khi app đã bị tắt.
class LendActivityMonitor: DeviceActivityMonitor {
    /// Phiên dưới 16 phút: cảnh báo chính là lúc hết giờ (xem `LendTiming`).
    /// Phiên dài hơn không đặt `warningTime` nên hàm này không được gọi.
    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        LendController.scheduleDidFinish(activityName: activity.rawValue)
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        LendController.scheduleDidFinish(activityName: activity.rawValue)
    }
}
