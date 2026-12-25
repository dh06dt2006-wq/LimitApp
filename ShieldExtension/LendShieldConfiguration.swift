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
        let expired = LendStore.session?.phase() == .expired
        return ShieldConfiguration(
            backgroundBlurStyle: .systemThickMaterial,
            icon: UIImage(systemName: expired ? "hourglass.bottomhalf.filled" : "lock.fill"),
            title: .init(text: expired ? "Hết giờ mượn máy" : "App này đang bị khóa", color: .label),
            subtitle: .init(
                text: expired
                    ? "Vui lòng trả máy lại cho chủ máy."
                    : "Chủ máy chỉ cho phép dùng một số app.",
                color: .secondaryLabel
            ),
            primaryButtonLabel: .init(text: "Đóng", color: .white),
            primaryButtonBackgroundColor: .systemBlue
        )
    }
}
