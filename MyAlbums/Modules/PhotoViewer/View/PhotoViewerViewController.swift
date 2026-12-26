//
//  PhotoViewerViewController.swift
//  MyAlbums
//

import Combine
import UIKit

/// Shows one item at a time and lets the user swipe to the next and previous ones.
final class PhotoViewerViewController: UIViewController {
    // MARK: - Properties
    private let viewModel: PhotoViewerViewModelProtocol
    private let pageViewController = UIPageViewController(transitionStyle: .scroll,
                                                          navigationOrientation: .horizontal,
                                                          options: [.interPageSpacing: 16])
    private lazy var statePresenter = StatePresenter(container: view)
    private lazy var shareButton = UIBarButtonItem(systemItem: .action,
                                                   primaryAction: UIAction { [viewModel] _ in viewModel.share() })
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Lifecycle
    init(viewModel: PhotoViewerViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupNavigationBar()
        setupPages()
        bindViewModel()
    }

    override func accessibilityPerformEscape() -> Bool {
        viewModel.close()
        return true
    }

    // MARK: - Setup
    private func setupNavigationBar() {
        let closeButton = UIBarButtonItem(systemItem: .close,
                                          primaryAction: UIAction { [viewModel] _ in viewModel.close() })
        closeButton.accessibilityLabel = String(localized: "Close")
        closeButton.accessibilityIdentifier = "CloseButton"
        shareButton.accessibilityLabel = String(localized: "Share")
        shareButton.accessibilityIdentifier = "ShareButton"
        navigationItem.leftBarButtonItem = closeButton
        navigationItem.rightBarButtonItem = shareButton
    }

    private func setupPages() {
        pageViewController.dataSource = self
        pageViewController.delegate = self
        addChild(pageViewController)
        pageViewController.view.frame = view.bounds
        pageViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(pageViewController.view)
        pageViewController.didMove(toParent: self)
    }

    private func bindViewModel() {
        viewModel.currentItemPublisher
            .sink { [weak self] item in self?.show(item) }
            .store(in: &cancellables)
        viewModel.isSharingPublisher
            .sink { [weak self] isSharing in self?.shareButton.isEnabled = !isSharing }
            .store(in: &cancellables)
        viewModel.errorPublisher
            .sink { [weak self] message in
                self?.statePresenter.showError(message, hasContent: true) {
                    self?.statePresenter.hideBanner()
                    self?.viewModel.share()
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Private methods
    private func show(_ item: MediaItem) {
        title = MediaDescription.title(for: item)
        statePresenter.hideBanner()
        guard currentPage?.item.id != item.id else { return }
        pageViewController.setViewControllers([page(for: item)], direction: .forward, animated: false)
        viewModel.didShow(item)
    }

    private var currentPage: MediaPageViewController? {
        pageViewController.viewControllers?.first as? MediaPageViewController
    }

    private func page(for item: MediaItem) -> MediaPageViewController {
        MediaPageViewController(item: item) { [viewModel] in viewModel.content(for: item) }
    }
}

// MARK: - UIPageViewControllerDataSource
extension PhotoViewerViewController: UIPageViewControllerDataSource, UIPageViewControllerDelegate {
    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerBefore viewController: UIViewController) -> UIViewController? {
        guard let page = viewController as? MediaPageViewController else { return nil }
        return viewModel.item(before: page.item).map(self.page)
    }

    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerAfter viewController: UIViewController) -> UIViewController? {
        guard let page = viewController as? MediaPageViewController else { return nil }
        return viewModel.item(after: page.item).map(self.page)
    }

    func pageViewController(_ pageViewController: UIPageViewController,
                            didFinishAnimating finished: Bool,
                            previousViewControllers: [UIViewController],
                            transitionCompleted completed: Bool) {
        guard completed, let item = currentPage?.item else { return }
        viewModel.didShow(item)
        UIAccessibility.post(notification: .screenChanged, argument: currentPage?.view)
    }
}
