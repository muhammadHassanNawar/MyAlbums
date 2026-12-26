//
//  ThumbnailView.swift
//  MyAlbums
//

import Combine
import UIKit

/// Shows the thumbnail of an item, and never the one of an earlier item.
final class ThumbnailView: UIImageView {
    private var request: AnyCancellable?

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentMode = .scaleAspectFill
        clipsToBounds = true
        backgroundColor = .secondarySystemBackground
        accessibilityIgnoresInvertColors = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    /// - Parameter side: The side of the square on screen, in points.
    func show(_ item: MediaItem?, side: CGFloat, loader: any MediaLoading) {
        clear()
        guard let item = item else {
            contentMode = .center
            image = UIImage(systemName: "photo.on.rectangle")
            tintColor = .secondaryLabel
            return
        }
        contentMode = .scaleAspectFill
        request = loader.loadThumbnail(for: item, pixels: side * traitCollection.displayScale) { [weak self] image in
            if let image = image { self?.image = image }
        }
    }

    func clear() {
        request?.cancel()
        request = nil
        image = nil
    }
}
