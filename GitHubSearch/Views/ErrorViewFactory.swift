import UIKit

enum ErrorViewFactory {
    static func makeView(for error: ServiceError, onRetry: (() -> Void)? = nil) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = backgroundColor(for: error)
        container.layer.cornerRadius = 12

        let iconView = UIImageView(image: icon(for: error))
        iconView.translatesAutoresizingMaskIntoConstraints = false
        iconView.tintColor = tintColor(for: error)
        iconView.contentMode = .scaleAspectFit

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .boldSystemFont(ofSize: 17)
        titleLabel.textColor = .label
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.text = title(for: error)

        let messageLabel = UILabel()
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.font = .systemFont(ofSize: 15)
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.text = error.localizedMessage

        container.addSubview(iconView)
        container.addSubview(titleLabel)
        container.addSubview(messageLabel)

        NSLayoutConstraint.activate([
            iconView.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            iconView.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 36),
            iconView.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),

            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            messageLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            messageLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16)
        ])

        if error.supportsRetry, let onRetry {
            let retryButton = UIButton(type: .system)
            retryButton.translatesAutoresizingMaskIntoConstraints = false
            retryButton.setTitle("重试", for: .normal)
            retryButton.titleLabel?.font = .boldSystemFont(ofSize: 16)
            retryButton.addAction(UIAction { _ in onRetry() }, for: .touchUpInside)
            container.addSubview(retryButton)

            NSLayoutConstraint.activate([
                retryButton.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 16),
                retryButton.centerXAnchor.constraint(equalTo: container.centerXAnchor),
                retryButton.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
            ])
        } else {
            NSLayoutConstraint.activate([
                messageLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20)
            ])
        }

        return container
    }

    private static func title(for error: ServiceError) -> String {
        switch error {
        case .userNotFound:
            return "用户不存在"
        case .rateLimited:
            return "API 限流"
        case .networkUnavailable:
            return "网络不可用"
        case .invalidResponse, .decodingFailed:
            return "请求失败"
        }
    }

    private static func icon(for error: ServiceError) -> UIImage? {
        let symbolName: String
        switch error {
        case .userNotFound:
            symbolName = "person.crop.circle.badge.questionmark"
        case .rateLimited:
            symbolName = "hourglass"
        case .networkUnavailable:
            symbolName = "wifi.slash"
        case .invalidResponse, .decodingFailed:
            symbolName = "exclamationmark.triangle"
        }
        return UIImage(systemName: symbolName)
    }

    private static func tintColor(for error: ServiceError) -> UIColor {
        switch error {
        case .userNotFound:
            return .systemOrange
        case .rateLimited:
            return .systemRed
        case .networkUnavailable:
            return .systemBlue
        case .invalidResponse, .decodingFailed:
            return .systemGray
        }
    }

    private static func backgroundColor(for error: ServiceError) -> UIColor {
        switch error {
        case .userNotFound:
            return UIColor.systemOrange.withAlphaComponent(0.12)
        case .rateLimited:
            return UIColor.systemRed.withAlphaComponent(0.12)
        case .networkUnavailable:
            return UIColor.systemBlue.withAlphaComponent(0.12)
        case .invalidResponse, .decodingFailed:
            return UIColor.secondarySystemBackground
        }
    }
}
