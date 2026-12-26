//
//  ProfileViewController.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Combine
import UIKit

final class ProfileViewController: UIViewController {
    private enum Section: Int, CaseIterable {
        case userInfo
        case albums
    }

    // MARK: - Outlets
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var loadingView: UIActivityIndicatorView!

    // MARK: - Properties
    private let viewModel: ProfileViewModelProtocol
    private let refreshControl = UIRefreshControl()
    private lazy var statePresenter = StatePresenter(container: view)
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Lifecycle
    init(viewModel: ProfileViewModelProtocol) {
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
        bindViewModel()
        viewModel.load()
    }

    // MARK: - Setup
    private func setupTableView() {
        tableView.register(ProfileInfoCell.self)
        tableView.register(AlbumCell.self)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refresh), for: .valueChanged)
    }

    private func bindViewModel() {
        viewModel.statePublisher
            .sink { [weak self] state in self?.render(state) }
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
            tableView.reloadData()
        case .failed(let message):
            stopLoading()
            statePresenter.showError(message, hasContent: viewModel.numberOfAlbums > 0) { [weak self] in
                self?.viewModel.load()
            }
        }
    }

    private func stopLoading() {
        loadingView.stopAnimating()
        refreshControl.endRefreshing()
    }

    @objc private func refresh() {
        viewModel.load()
    }
}

// MARK: - UITableViewDataSource
extension ProfileViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch Section(rawValue: section) {
        case .userInfo: return viewModel.userInfo == nil ? 0 : 1
        case .albums: return viewModel.numberOfAlbums
        case nil: return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let userInfo = viewModel.userInfo, Section(rawValue: indexPath.section) == .userInfo {
            let cell: ProfileInfoCell = tableView.dequeueReusableCell(for: indexPath)
            cell.configure(with: userInfo)
            return cell
        }
        let cell: AlbumCell = tableView.dequeueReusableCell(for: indexPath)
        cell.configure(title: viewModel.albumTitle(at: indexPath.row))
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ProfileViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard Section(rawValue: indexPath.section) == .albums else { return }
        viewModel.didSelectAlbum(at: indexPath.row)
    }
}
