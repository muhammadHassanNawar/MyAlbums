//
//  PhotoDetailsViewController.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import SDWebImage
import UIKit

final class PhotoDetailsViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet private weak var zoomableImageView: ZoomableImageView!
    @IBOutlet private weak var shareButton: UIButton!
    @IBOutlet private weak var closeButton: UIButton!
    @IBOutlet private weak var errorLabel: UILabel!

    // MARK: - Properties
    private let viewModel: PhotoDetailsViewModelProtocol

    // MARK: - Lifecycle
    init(viewModel: PhotoDetailsViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: String(describing: Self.self), bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAccessibility()
        loadPhoto()
    }

    // MARK: - Private methods
    private func setupAccessibility() {
        shareButton.accessibilityLabel = String(localized: "Share")
        closeButton.accessibilityLabel = String(localized: "Close")
        zoomableImageView.imageView.isAccessibilityElement = true
        zoomableImageView.imageView.accessibilityLabel = viewModel.photoTitle
    }

    private func loadPhoto() {
        let imageView = zoomableImageView.imageView
        imageView.sd_imageIndicator = SDWebImageActivityIndicator.large
        imageView.sd_setImage(with: viewModel.photoURL,
                              placeholderImage: nil,
                              options: .retryFailed) { [weak self] image, _, _, _ in
            self?.errorLabel.isHidden = image != nil
        }
    }

    // MARK: - Actions
    @IBAction private func shareTapped() {
        viewModel.didTapShare()
    }

    @IBAction private func closeTapped() {
        viewModel.didTapClose()
    }
}
