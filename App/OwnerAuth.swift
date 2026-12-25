import LocalAuthentication

/// Xác nhận chủ máy bằng Face ID / Touch ID, hoặc mật mã máy.
enum OwnerAuth {
    /// Máy không đặt mật mã thì không thể mở khóa phiên, nên phải kiểm tra trước khi bắt đầu.
    static var isAvailable: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    static func confirm(_ reason: String) async -> Bool {
        (try? await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
    }
}
