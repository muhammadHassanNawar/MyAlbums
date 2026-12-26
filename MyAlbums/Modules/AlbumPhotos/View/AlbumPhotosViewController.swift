//
//  AlbumPhotosViewController.swift
//  MyAlbums
//

import Combine
import UIKit

final class AlbumPhotosViewController: UIViewController {
    // MARK: - Outlets
    @IBOutlet private(set) weak var collectionView: UICollectionView!
    @IBOutlet private weak var loadingView: UIActivityIndicatorView!

    // MARK: - Properties
    let viewModel: AlbumPhotosViewModelProtocol
    private(set) lazy var statePresenter = StatePresenter(container: view)
    private var cancellables = Set<AnyCancellable>()
    var isSelecting = false
    private var layout: GridLayout { GridLayout(width: collectionView.bounds.width) }
    private var thumbnailPixels: CGFloat { layout.side * traitCollection.displayScale }

    // MARK: - Lifecycle
    init(viewModel: AlbumPhotosViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: String(describing: Self.self), bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        setupCollectionView()
        if viewModel.supportsSearch { setupSearch() }
        bindViewModel()
        updateButtons()
        viewModel.load()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isSelecting { setSelecting(false) }
    }

    override func viewWillTransition(to size: CGSize, with coordinator: UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        // Keeps the same photo in view when the number of columns changes.
        let center = collectionView.indexPathsForVisibleItems.sorted()
        let middle = center.isEmpty ? nil : center[center.count / 2]
        coordinator.animate { [weak self] _ in
            self?.collectionView.collectionViewLayout.invalidateLayout()
            guard let middle = middle else { return }
            self?.collectionView.scrollToItem(at: middle, at: .centeredVertically, animated: false)
        }
    }

    // MARK: - Setup
    private func setupCollectionView() {
        collectionView.register(MediaCell.self)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.prefetchDataSource = self
        collectionView.dragDelegate = self
        collectionView.dropDelegate = self
        collectionView.dragInteractionEnabled = !viewModel.isPicker
        collectionView.allowsMultipleSelection = viewModel.isPicker
        collectionView.alwaysBounceVertical = true
        collectionView.keyboardDismissMode = .onDrag
        collectionView.accessibilityIdentifier = "PhotoGrid"
    }

    private func setupSearch() {
        let searchController = UISearchController(searchResultsController: nil)
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = String(localized: "Search by title")
        searchController.searchResultsUpdater = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        navigationItem.keepSearchBarStacked()
        definesPresentationContext = true
    }

    private func bindViewModel() {
        viewModel.titlePublisher
            .sink { [weak self] title in self?.title = title }
            .store(in: &cancellables)
        viewModel.statePublisher
            .sink { [weak self] state in self?.render(state) }
            .store(in: &cancellables)
        viewModel.updatePublisher
            .sink { [weak self] update in self?.follow(update) }
            .store(in: &cancellables)
        viewModel.undoPublisher
            .sink { [weak self, viewModel] change in
                self?.statePresenter.showUndo(for: change, onUndo: { viewModel.undo(change) }, onEnd: {})
            }
            .store(in: &cancellables)
        viewModel.editErrorPublisher
            .sink { [weak self] message in self?.showAlert(for: message) }
            .store(in: &cancellables)
    }

    // MARK: - Private methods
    private func render(_ state: ViewState) {
        switch state {
        case .idle:
            loadingView.stopAnimating()
        case .loading:
            statePresenter.hideAll()
            loadingView.startAnimating()
        case .loaded:
            loadingView.stopAnimating()
            updateButtons()
        case .failed(let message):
            loadingView.stopAnimating()
            statePresenter.showError(message, hasContent: viewModel.hasItems) { [weak self] in
                self?.viewModel.load()
            }
        }
    }

    private func follow(_ update: GridUpdate) {
        switch update {
        case .reload:
            collectionView.reloadData()
        case .batch(let change, let apply):
            // A grid that is not on screen has nothing to animate.
            guard collectionView.window != nil else {
                apply()
                collectionView.reloadData()
                break
            }
            collectionView.performBatchUpdates {
                apply()
                collectionView.deleteItems(at: change.removed.map { IndexPath(item: $0, section: 0) })
                collectionView.insertItems(at: change.inserted.map { IndexPath(item: $0, section: 0) })
            }
            // Only cells that already exist need their content again.
            let updated = change.updated.map { IndexPath(item: $0, section: 0) }
            collectionView.reconfigureItems(at: updated.filter(collectionView.indexPathsForVisibleItems.contains))
        }
        collectionView.backgroundView = viewModel.emptyMessage.map(EmptyLabel.init)
        updateButtons()
    }

    private func items(at indexPaths: [IndexPath]) -> [MediaItem] {
        // Prefetching may still ask for items that were just removed.
        indexPaths.filter { $0.item < viewModel.numberOfItems }.map { viewModel.item(at: $0.item) }
    }
}

// MARK: - UISearchResultsUpdating
extension AlbumPhotosViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.search(for: searchController.searchBar.text ?? "")
    }
}

// MARK: - UICollectionViewDataSource
extension AlbumPhotosViewController: UICollectionViewDataSource, UICollectionViewDataSourcePrefetching {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.numberOfItems
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell: MediaCell = collectionView.dequeueReusableCell(for: indexPath)
        cell.configure(with: viewModel.item(at: indexPath.item), side: layout.side, loader: viewModel.mediaLoader)
        cell.accessibilityCustomActions = moveActions(for: cell)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        viewModel.mediaLoader.startPreparingThumbnails(for: items(at: indexPaths), pixels: thumbnailPixels)
    }

    func collectionView(_ collectionView: UICollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath]) {
        viewModel.mediaLoader.stopPreparingThumbnails(for: items(at: indexPaths), pixels: thumbnailPixels)
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension AlbumPhotosViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: layout.side, height: layout.side)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        GridLayout.spacing
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        GridLayout.spacing
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard !isSelecting, !viewModel.isPicker else { return updateButtons() }
        collectionView.deselectItem(at: indexPath, animated: false)
        viewModel.didSelectItem(at: indexPath.item)
    }

    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        updateButtons()
    }
}
