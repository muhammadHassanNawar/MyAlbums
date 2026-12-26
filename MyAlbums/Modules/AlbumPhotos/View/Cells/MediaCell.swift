//
//  MediaCell.swift
//  MyAlbums
//

import UIKit

/// A square thumbnail that also tells Live Photos and videos apart.
final class MediaCell: UICollectionViewCell {
    private let thumbnailView = ThumbnailView(frame: .zero)
    private let badgeView = MediaBadgeView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        thumbnailView.frame = contentView.bounds
        thumbnailView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        contentView.addSubview(thumbnailView)
        badgeView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(badgeView)
        NSLayoutConstraint.activate([
            badgeView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            badgeView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            badgeView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -4)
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
