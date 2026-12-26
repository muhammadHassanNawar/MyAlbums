//
//  EmptyLabel.swift
//  MyAlbums
//

import UIKit

/// Explains why a list is empty, behind the list.
final class EmptyLabel: UIView {
    init(message: String) {
        super.init(frame: .zero)
        let label = UILabel.multiline(message, style: .body)
        label.textColor = .secondaryLabel
        label.accessibilityIdentifier = "EmptyLabel"
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: 24),
            label.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -24),
            label.centerYAnchor.constraint(equalTo: safeAreaLayoutGuide.centerYAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }
}
