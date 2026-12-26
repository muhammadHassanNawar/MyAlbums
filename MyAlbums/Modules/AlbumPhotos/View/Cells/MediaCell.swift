//
//  MediaCell.swift
//  MyAlbums
//

import UIKit

/// A square thumbnail that also tells Live Photos and videos apart.
final class MediaCell: UICollectionViewCell {
    private let thumbnailView = ThumbnailView(frame: .zero)
    private let badgeView = MediaBadgeView()
    private let checkmarkView = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))

    override var isSelected: Bool {
        didSet {
            checkmarkView.isHidden = !isSelected
            thumbnailView.alpha = isSelected ? 0.6 : 1
            accessibilityTraits = isSelected ? [.image, .button, .selected] : [.image, .button]
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        thumbnailView.frame = contentView.bounds
        thumbnailView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        contentView.addSubview(thumbnailView)
        checkmarkView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(paletteColors: [.white, .systemBlue])
        checkmarkView.isHidden = true
        [badgeView, checkmarkView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        NSLayoutConstraint.activate([
            badgeView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            badgeView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            badgeView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -4),
            checkmarkView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
            checkmarkView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6)
        ])
        isAccessibilityElement = true
        accessibilityIdentifier = "PhotoCell"
        accessibilityTraits = [.image, .button]
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        thumbnailView.clear()
    }

    /// - Parameter side: The side of the cell, in points.
    func configure(with item: MediaItem, side: CGFloat, loader: any MediaLoading) {
        accessibilityLabel = MediaDescription.label(for: item)
        badgeView.configure(with: item.kind)
        thumbnailView.show(item, side: side, loader: loader)
    }
}
