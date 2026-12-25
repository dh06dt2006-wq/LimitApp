import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Màn hình hiện lên khi người mượn mở app bị chặn.
class LendShieldConfiguration: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration { make() }

    override func configuration(
        shielding application: Application, in category: ActivityCategory
    ) -> ShieldConfiguration { make() }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration { make() }

    override func configuration(
        shielding webDomain: WebDomain, in category: ActivityCategory
    ) -> ShieldConfiguration { make() }

    private func make() -> ShieldConfiguration {
        guard LendStore.session?.phase() == .expired else {
            return shield(
                symbol: "lock.fill", title: String(localized: "App này đang bị khóa"),
                subtitle: String(localized: "Chủ máy chỉ cho phép dùng một số app.")
            )
        }
        if LendStore.moreTimeRequested {
            return shield(
                symbol: "paperplane.fill", title: String(localized: "Đã gửi yêu cầu"),
                subtitle: String(localized: "Hãy đưa máy cho chủ máy để được dùng thêm.")
            )
        }
        return shield(
            symbol: "hourglass.bottomhalf.filled", title: String(localized: "Hết giờ mượn máy"),
            subtitle: String(localized: "Vui lòng trả máy lại cho chủ máy."), secondaryButton: String(localized: "Xin thêm giờ")
        )
    }

    private func shield(
        symbol: String, title: String, subtitle: String, secondaryButton: String? = nil
    ) -> ShieldConfiguration {
        ShieldConfiguration(
            backgroundBlurStyle: .systemThickMaterial,
            icon: UIImage(systemName: symbol)?.withTintColor(.systemIndigo, renderingMode: .alwaysOriginal),
            title: .init(text: title, color: .label),
            subtitle: .init(text: subtitle, color: .secondaryLabel),
            primaryButtonLabel: .init(text: String(localized: "Đóng"), color: .white),
            primaryButtonBackgroundColor: .systemIndigo,
            secondaryButtonLabel: secondaryButton.map { .init(text: $0, color: .systemIndigo) }
        )
    }
}
