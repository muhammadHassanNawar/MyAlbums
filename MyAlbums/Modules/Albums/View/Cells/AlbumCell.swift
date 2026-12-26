//
//  AlbumCell.swift
//  MyAlbums
//

import UIKit

/// Shows an album's cover, name and number of items.
final class AlbumCell: UITableViewCell {
    private enum Constants {
        static let coverSide: CGFloat = 60
    }

    private let coverView = ThumbnailView(frame: .zero)
    private let titleLabel = UILabel.multiline("", style: .body)
    private let countLabel = UILabel.multiline("", style: .subheadline)

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessibilityIdentifier = "AlbumCell"
        accessoryType = .disclosureIndicator
        coverView.layer.cornerRadius = 8
        countLabel.textColor = .secondaryLabel
        [titleLabel, countLabel].forEach { $0.textAlignment = .natural }

        let textStack = UIStackView(arrangedSubviews: [titleLabel, countLabel])
        textStack.axis = .vertical
        textStack.spacing = 2
        let stackView = UIStackView(arrangedSubviews: [coverView, textStack])
        stackView.spacing = 12
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        let margins = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            coverView.widthAnchor.constraint(equalToConstant: Constants.coverSide),
            coverView.heightAnchor.constraint(equalToConstant: Constants.coverSide),
            stackView.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        coverView.clear()
    }

    func configure(with album: Album, loader: any MediaLoading) {
        titleLabel.text = album.title
        countLabel.text = String(localized: "\(album.itemCount) items")
        coverView.show(album.cover, side: Constants.coverSide, loader: loader)
        isAccessibilityElement = true
        accessibilityLabel = album.title
        accessibilityValue = countLabel.text
        accessibilityTraits = .button
    }
}
