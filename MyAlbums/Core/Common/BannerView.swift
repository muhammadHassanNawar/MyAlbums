//
//  BannerView.swift
//  MyAlbums
//

import UIKit

/// A small notice above content that stays usable.
final class BannerView: UIView {
    init(symbolName: String, message: String, action: StateView.Action? = nil) {
        super.init(frame: .zero)
        accessibilityIdentifier = "BannerView"
        backgroundColor = .secondarySystemBackground

        let imageView = UIImageView(image: UIImage(systemName: symbolName))
        imageView.tintColor = .label
        imageView.isAccessibilityElement = false
        imageView.setContentHuggingPriority(.required, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.required, for: .horizontal)

        let label = UILabel.multiline(message, style: .subheadline)
        label.textAlignment = .natural
        label.textColor = .label
        label.accessibilityIdentifier = "BannerView.message"

        let textStack = UIStackView(arrangedSubviews: [imageView, label])
        textStack.spacing = 12
        textStack.alignment = .center
        let stackView = UIStackView(arrangedSubviews: [textStack])
        stackView.axis = .vertical
        if let action = action {
            var configuration = UIButton.Configuration.plain()
            configuration.title = action.title
            configuration.baseForegroundColor = .label
            configuration.background.strokeColor = .label
            configuration.background.strokeWidth = 1
            let button = UIButton(configuration: configuration, primaryAction: UIAction { _ in action.handler() })
            button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
            stackView.addArrangedSubview(button)
            stackView.spacing = 8
        }
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor, constant: -8),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}
