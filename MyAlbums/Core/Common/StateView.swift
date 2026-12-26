//
//  StateView.swift
//  MyAlbums
//

import UIKit

/// Fills a screen that has no content, and says why and what to do next.
final class StateView: UIView {
    struct Action {
        let title: String
        let handler: () -> Void
    }

    struct Content {
        let symbolName: String
        let title: String
        let message: String
        var primaryAction: Action?
        var secondaryAction: Action?
    }

    private let scrollView = UIScrollView()
    private let stackView = UIStackView()

    init(content: Content) {
        super.init(frame: .zero)
        accessibilityIdentifier = "StateView"
        backgroundColor = .systemBackground
        setupLayout()
        fill(with: content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    private func setupLayout() {
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 12
        [scrollView, stackView].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        addSubview(scrollView)
        scrollView.addSubview(stackView)

        // Centred when it fits, and scrollable when the text is very large.
        let centered = stackView.centerYAnchor.constraint(equalTo: scrollView.centerYAnchor)
        centered.priority = .defaultLow
        let guide = scrollView.contentLayoutGuide
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
            stackView.topAnchor.constraint(greaterThanOrEqualTo: guide.topAnchor, constant: 24),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: guide.bottomAnchor, constant: -24),
            stackView.centerXAnchor.constraint(equalTo: scrollView.frameLayoutGuide.centerXAnchor),
            stackView.widthAnchor.constraint(lessThanOrEqualToConstant: 420),
            stackView.widthAnchor.constraint(lessThanOrEqualTo: scrollView.frameLayoutGuide.widthAnchor,
                                             constant: -48),
            guide.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            guide.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.frameLayoutGuide.heightAnchor),
            centered
        ])
    }

    private func fill(with content: Content) {
        let imageView = UIImageView(image: UIImage(systemName: content.symbolName))
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(textStyle: .largeTitle, scale: .large)
        imageView.tintColor = .secondaryLabel
        imageView.isAccessibilityElement = false

        let titleLabel = UILabel.multiline(content.title, style: .title2)
        titleLabel.accessibilityTraits = .header
        let messageLabel = UILabel.multiline(content.message, style: .body)
        messageLabel.accessibilityIdentifier = "StateView.message"

        [imageView, titleLabel, messageLabel].forEach(stackView.addArrangedSubview)
        stackView.setCustomSpacing(24, after: messageLabel)
        if let action = content.primaryAction {
            stackView.addArrangedSubview(button(for: action, configuration: .borderedProminent()))
        }
        if let action = content.secondaryAction {
            stackView.addArrangedSubview(button(for: action, configuration: .plain()))
        }
    }

    private func button(for action: Action, configuration: UIButton.Configuration) -> UIButton {
        var configuration = configuration
        configuration.title = action.title
        configuration.titleAlignment = .center
        let button = UIButton(configuration: configuration, primaryAction: UIAction { _ in action.handler() })
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        return button
    }
}

// MARK: - Error content
extension StateView.Content {
    static func error(_ message: ErrorMessage, onRetry: @escaping () -> Void) -> Self {
        StateView.Content(symbolName: "exclamationmark.triangle",
                          title: message.title,
                          message: message.explanation + "\n" + message.suggestion,
                          primaryAction: StateView.Action(title: String(localized: "Try Again"), handler: onRetry))
    }
}
