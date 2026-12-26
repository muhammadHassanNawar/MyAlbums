//
//  AlbumsViewController.swift
//  MyAlbums
//

import Combine
import UIKit

final class AlbumsViewController: UIViewController {
    enum Section: Int, CaseIterable {
        case owner
        case albums
    }

    // MARK: - Outlets
    @IBOutlet private(set) weak var tableView: UITableView!
    @IBOutlet private weak var loadingView: UIActivityIndicatorView!

    // MARK: - Properties
    let viewModel: AlbumsViewModelProtocol
    private(set) lazy var statePresenter = StatePresenter(container: view)
    private let refreshControl = UIRefreshControl()
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Lifecycle
    init(viewModel: AlbumsViewModelProtocol) {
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
        setupTableView()
        setupSearch()
        bindViewModel()
        viewModel.load(isRefresh: false)
    }

    // MARK: - Setup
    private func setupTableView() {
        tableView.register(AlbumCell.self)
        tableView.register(OwnerCell.self)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.accessibilityIdentifier = "AlbumsTable"
        tableView.refreshControl = refreshControl
        refreshControl.addAction(UIAction { [weak self] _ in self?.viewModel.load(isRefresh: true) },
                                 for: .valueChanged)
    }

    private func setupSearch() {
        let searchController = UISearchController(searchResultsController: nil)
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = String(localized: "Search albums")
        searchController.searchResultsUpdater = self
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        navigationItem.keepSearchBarStacked()
        definesPresentationContext = true
    }

    private func bindViewModel() {
        viewModel.statePublisher
            .sink { [weak self] state in self?.render(state) }
            .store(in: &cancellables)
        viewModel.albumsDidChangePublisher
            .sink { [weak self] in self?.reloadAlbums() }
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
            showNotice()
        case .failed(let message):
            stopLoading()
            statePresenter.showError(message, hasContent: viewModel.hasAlbums) { [weak self] in
                self?.viewModel.load(isRefresh: true)
            }
        }
    }

    private func showNotice() {
        guard let notice = viewModel.offlineNotice else {
            statePresenter.hideBanner()
            return
        }
        statePresenter.showBanner(BannerView(symbolName: "wifi.slash", message: notice))
    }

    private func reloadAlbums() {
        tableView.reloadData()
        tableView.backgroundView = viewModel.emptyMessage.map(EmptyLabel.init)
    }

    private func stopLoading() {
        loadingView.stopAnimating()
        refreshControl.endRefreshing()
    }
}

// MARK: - UISearchResultsUpdating
extension AlbumsViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        viewModel.search(for: searchController.searchBar.text ?? "")
    }
}

// MARK: - UITableViewDataSource
extension AlbumsViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch Section(rawValue: section) {
        case .owner: return viewModel.owner == nil ? 0 : 1
        case .albums: return viewModel.numberOfAlbums
        case nil: return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let owner = viewModel.owner, Section(rawValue: indexPath.section) == .owner {
            let cell: OwnerCell = tableView.dequeueReusableCell(for: indexPath)
            cell.configure(with: owner)
            return cell
        }
        let cell: AlbumCell = tableView.dequeueReusableCell(for: indexPath)
        cell.configure(with: viewModel.album(at: indexPath.row), loader: viewModel.mediaLoader)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension AlbumsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard Section(rawValue: indexPath.section) == .albums else { return }
        viewModel.didSelectAlbum(at: indexPath.row)
    }
}
