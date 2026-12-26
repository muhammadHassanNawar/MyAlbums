//
//  AlbumPhotosViewController.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Combine
import UIKit

final class AlbumPhotosViewController: UIViewController {
    private enum Constants {
        static let numberOfColumns: CGFloat = 3
        static let spacing: CGFloat = 2
    }

    // MARK: - Outlets
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var loadingView: UIActivityIndicatorView!
    @IBOutlet private weak var emptyLabel: UILabel!

    // MARK: - Properties
    private let viewModel: AlbumPhotosViewModelProtocol
    private let refreshControl = UIRefreshControl()
    private lazy var statePresenter = StatePresenter(container: view)
    private var cancellables = Set<AnyCancellable>()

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
        title = viewModel.title
        navigationItem.largeTitleDisplayMode = .never
        searchBar.delegate = self
        setupCollectionView()
        bindViewModel()
        viewModel.load()
    }

    // MARK: - Setup
    private func setupCollectionView() {
        collectionView.register(PhotoCell.self)
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.keyboardDismissMode = .onDrag
        collectionView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refresh), for: .valueChanged)
    }

    private func bindViewModel() {
        viewModel.statePublisher
            .sink { [weak self] state in self?.render(state) }
            .store(in: &cancellables)

        viewModel.photosDidChangePublisher
            .sink { [weak self] in self?.reloadPhotos() }
            .store(in: &cancellables)
    }

    // MARK: - Private methods
    private func render(_ state: ViewState) {
        switch state {
        case .idle:
            stopLoading()
        case .loading:
            statePresenter.hideAll()
            if !refreshControl.isRefreshing { loadingView.startAnimating() }
        case .loaded:
            stopLoading()
        case .failed(let message):
            stopLoading()
            statePresenter.showError(message, hasContent: viewModel.hasPhotos) { [weak self] in
                self?.viewModel.load()
            }
        }
    }

    private func reloadPhotos() {
        emptyLabel.text = viewModel.emptyMessage
        emptyLabel.isHidden = viewModel.emptyMessage == nil
        collectionView.reloadData()
    }

    private var cellSide: CGFloat {
        let totalSpacing = Constants.spacing * (Constants.numberOfColumns - 1)
        // Rounded down so that rounding never pushes the last column to the next row.
        return max(((collectionView.bounds.width - totalSpacing) / Constants.numberOfColumns).rounded(.down), 0)
    }

    private func stopLoading() {
        loadingView.stopAnimating()
        refreshControl.endRefreshing()
    }

    @objc private func refresh() {
        viewModel.load()
    }
}

// MARK: - UICollectionViewDataSource
extension AlbumPhotosViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.numberOfPhotos
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell: PhotoCell = collectionView.dequeueReusableCell(for: indexPath)
        cell.configure(with: viewModel.photo(at: indexPath.item), side: cellSide)
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension AlbumPhotosViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        CGSize(width: cellSide, height: cellSide)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        Constants.spacing
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        Constants.spacing
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.didSelectPhoto(at: indexPath.item)
    }
}

// MARK: - UISearchBarDelegate
extension AlbumPhotosViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.search(for: searchText)
    }

    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(true, animated: true)
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(false, animated: true)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = nil
        searchBar.resignFirstResponder()
        viewModel.search(for: "")
    }
}
