//
//  MediaPageViewController.swift
//  MyAlbums
//

import AVKit
import PhotosUI
import UIKit

/// One page of the viewer: a photo, Live Photo or video, with its download progress and errors.
final class MediaPageViewController: UIViewController {
    let item: MediaItem

    private let makeContent: () -> AsyncThrowingStream<MediaContentEvent, Error>
    private let zoomView = ZoomableImageView()
    private let badgeView = MediaBadgeView()
    private lazy var downloadView = DownloadProgressView { [weak self] in self?.cancelDownload() }
    private lazy var statePresenter = StatePresenter(container: view)
    private var loadTask: Task<Void, Never>?
    private var isLoaded = false

    // MARK: - Lifecycle
    init(item: MediaItem, makeContent: @escaping () -> AsyncThrowingStream<MediaContentEvent, Error>) {
        self.item = item
        self.makeContent = makeContent
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    deinit {
        loadTask?.cancel()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !isLoaded, loadTask == nil { load() }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        zoomView.setZoomScale(zoomView.minimumZoomScale, animated: false)
        children.compactMap { $0 as? AVPlayerViewController }.forEach { $0.player?.pause() }
        // A download that the user swiped away from starts again when the page comes back.
        if !isLoaded {
            loadTask?.cancel()
            loadTask = nil
        }
    }

    // MARK: - Setup
    private func setupViews() {
        fill(view, with: zoomView)
        zoomView.imageView.isAccessibilityElement = true
        zoomView.imageView.accessibilityLabel = MediaDescription.label(for: item)
        zoomView.imageView.accessibilityIdentifier = "ViewerImage"

        badgeView.configure(with: item.kind)
        [badgeView, downloadView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        downloadView.isHidden = true
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            badgeView.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 16),
            badgeView.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            downloadView.centerXAnchor.constraint(equalTo: guide.centerXAnchor),
            downloadView.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -24),
            downloadView.widthAnchor.constraint(lessThanOrEqualTo: guide.widthAnchor, constant: -48),
            downloadView.widthAnchor.constraint(greaterThanOrEqualToConstant: 240)
        ])
    }

    private func fill(_ container: UIView, with subview: UIView) {
        subview.frame = container.bounds
        subview.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.insertSubview(subview, at: 0)
    }

    // MARK: - Loading
    private func load() {
        statePresenter.hideAll()
        let events = makeContent()
        loadTask = Task { [weak self] in
            do {
                for try await event in events { self?.show(event) }
                self?.finishLoading()
            } catch is CancellationError {
                self?.downloadView.isHidden = true
            } catch {
                self?.show(error)
            }
        }
    }

    private func finishLoading() {
        loadTask = nil
        downloadView.isHidden = true
    }

    private func cancelDownload() {
        loadTask?.cancel()
        finishLoading()
        let retry = StateView.Action(title: String(localized: "Download")) { [weak self] in self?.load() }
        statePresenter.showBanner(BannerView(symbolName: "icloud.and.arrow.down",
                                             message: String(localized: "The download was cancelled."),
                                             action: retry))
    }

    private func show(_ error: Error) {
        finishLoading()
        statePresenter.showError(ErrorMessage(error), hasContent: zoomView.imageView.image != nil) { [weak self] in
            self?.load()
        }
    }

    private func show(_ event: MediaContentEvent) {
        switch event {
        case .preview(let image):
            if !isLoaded { zoomView.imageView.image = image }
        case .progress(let fraction):
            downloadView.isHidden = fraction >= 1
            downloadView.setProgress(fraction)
        case .content(let content):
            isLoaded = true
            show(content)
        }
    }

    private func show(_ content: MediaContent) {
        switch content {
        case .image(let image):
            zoomView.imageView.image = image
        case .livePhoto(let livePhoto):
            let livePhotoView = PHLivePhotoView()
            livePhotoView.contentMode = .scaleAspectFit
            livePhotoView.livePhoto = livePhoto
            livePhotoView.isAccessibilityElement = true
            livePhotoView.accessibilityLabel = MediaDescription.label(for: item)
            livePhotoView.accessibilityHint = String(localized: "Touch and hold to play.")
            zoomView.isHidden = true
            fill(view, with: livePhotoView)
        case .video(let playerItem):
            let playerViewController = AVPlayerViewController()
            playerViewController.player = AVPlayer(playerItem: playerItem)
            addChild(playerViewController)
            zoomView.isHidden = true
            fill(view, with: playerViewController.view)
            playerViewController.didMove(toParent: self)
        }
    }
}
