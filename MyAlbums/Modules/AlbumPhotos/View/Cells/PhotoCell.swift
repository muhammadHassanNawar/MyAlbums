//
//  PhotoCell.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import SDWebImage
import UIKit

final class PhotoCell: UICollectionViewCell {
    @IBOutlet private weak var photoImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        photoImageView.sd_imageIndicator = SDWebImageActivityIndicator.medium
        isAccessibilityElement = true
        accessibilityIdentifier = "PhotoCell"
        accessibilityTraits = [.image, .button]
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoImageView.sd_cancelCurrentImageLoad()
        photoImageView.image = nil
    }

    /// - Parameter side: The side of the cell, in points.
    func configure(with photo: Photo, side: CGFloat) {
        accessibilityLabel = photo.title
        let pixels = side * traitCollection.displayScale
        photoImageView.sd_setImage(with: photo.imageURL(fittingPixels: pixels),
                                   placeholderImage: nil,
                                   options: .retryFailed)
    }
}
