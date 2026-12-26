//
//  ZoomableImageView.swift
//  MyAlbums
//

import UIKit

/// Shows an image that can be pinched, panned and double-tapped to zoom.
final class ZoomableImageView: UIScrollView {
    private enum Constants {
        static let doubleTapZoomScale: CGFloat = 2.5
        static let maximumZoomScale: CGFloat = 5
        static let accessibilityZoomStep: CGFloat = 1.5
    }

    let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        delegate = self
        minimumZoomScale = 1
        maximumZoomScale = Constants.maximumZoomScale
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false
        contentInsetAdjustmentBehavior = .never

        addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: contentLayoutGuide.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentLayoutGuide.trailingAnchor),
            imageView.topAnchor.constraint(equalTo: contentLayoutGuide.topAnchor),
            imageView.bottomAnchor.constraint(equalTo: contentLayoutGuide.bottomAnchor),
            imageView.widthAnchor.constraint(equalTo: frameLayoutGuide.widthAnchor),
            imageView.heightAnchor.constraint(equalTo: frameLayoutGuide.heightAnchor)
        ])

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        addGestureRecognizer(doubleTap)
        imageView.accessibilityCustomActions = [
            UIAccessibilityCustomAction(name: String(localized: "Zoom In")) { [weak self] _ in
                self?.zoomForAccessibility(by: Constants.accessibilityZoomStep) ?? false
            },
            UIAccessibilityCustomAction(name: String(localized: "Zoom Out")) { [weak self] _ in
                self?.zoomForAccessibility(by: 1 / Constants.accessibilityZoomStep) ?? false
            }
        ]
    }

    /// Pinching is not possible with VoiceOver, so zooming is also offered as an action.
    private func zoomForAccessibility(by factor: CGFloat) -> Bool {
        let scale = min(max(zoomScale * factor, minimumZoomScale), maximumZoomScale)
        guard scale != zoomScale else { return false }
        setZoomScale(scale, animated: false)
        let percent = Double(scale).formatted(.percent.precision(.fractionLength(0)))
        UIAccessibility.post(notification: .announcement, argument: String(localized: "Zoom \(percent)"))
        return true
    }

    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        guard zoomScale == minimumZoomScale else {
            setZoomScale(minimumZoomScale, animated: true)
            return
        }
        let center = gesture.location(in: imageView)
        let size = CGSize(width: bounds.width / Constants.doubleTapZoomScale,
                          height: bounds.height / Constants.doubleTapZoomScale)
        let origin = CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2)
        zoom(to: CGRect(origin: origin, size: size), animated: true)
    }
}

// MARK: - UIScrollViewDelegate
extension ZoomableImageView: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }
}
