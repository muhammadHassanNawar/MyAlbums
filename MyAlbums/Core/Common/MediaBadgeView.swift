//
//  MediaBadgeView.swift
//  MyAlbums
//

import UIKit

/// Marks Live Photos and videos.
final class MediaBadgeView: UIView {
    private let imageView = UIImageView()
    private let label = UILabel()

    init() {
        super.init(frame: .zero)
        backgroundColor = UIColor.black.withAlphaComponent(0.65)
        layer.cornerRadius = 4
        isUserInteractionEnabled = false
        imageView.tintColor = .white
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(textStyle: .caption2)
        label.textColor = .white
        label.font = .preferredFont(forTextStyle: .caption2)
        label.adjustsFontForContentSizeCategory = true
        // Badges sit inside small cells, so they stop growing before they cover the photo.
        maximumContentSizeCategory = .extraExtraLarge

        let stackView = UIStackView(arrangedSubviews: [imageView, label])
        stackView.spacing = 3
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func configure(with kind: MediaItem.Kind) {
        switch kind {
        case .photo:
            isHidden = true
        case .livePhoto:
            isHidden = false
            imageView.image = UIImage(systemName: "livephoto")
            label.text = String(localized: "Live")
        case .video(let duration):
            isHidden = false
            imageView.image = UIImage(systemName: "video.fill")
            label.text = MediaDescription.Duration.short(duration)
        }
    }
}
