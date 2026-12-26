//
//  DownloadProgressView.swift
//  MyAlbums
//

import UIKit

/// Shows how much of an original is downloaded, with a button to stop.
final class DownloadProgressView: UIView {
    private let progressView = UIProgressView(progressViewStyle: .default)
    private let label = UILabel.multiline("", style: .footnote)

    init(onCancel: @escaping () -> Void) {
        super.init(frame: .zero)
        accessibilityIdentifier = "DownloadProgressView"
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 12

        let cancelButton = UIButton(configuration: .plain(), primaryAction: UIAction { _ in onCancel() })
        cancelButton.configuration?.title = String(localized: "Cancel Download")
        cancelButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true

        let stackView = UIStackView(arrangedSubviews: [label, progressView, cancelButton])
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    /// - Parameter fraction: From 0 to 1.
    func setProgress(_ fraction: Double) {
        progressView.progress = Float(fraction)
        let percent = fraction.formatted(.percent.precision(.fractionLength(0)))
        label.text = String(localized: "Downloading the original: \(percent)")
    }
}
