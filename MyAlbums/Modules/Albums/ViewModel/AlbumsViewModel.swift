//
//  AlbumsViewModel.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
final class AlbumsViewModel: AlbumsViewModelProtocol {
    // MARK: - Properties
    let title = String(localized: "Albums")

    var statePublisher: AnyPublisher<ViewState, Never> { $state.eraseToAnyPublisher() }
    var albumsDidChangePublisher: AnyPublisher<Void, Never> { albumsDidChange.eraseToAnyPublisher() }
    var mediaLoader: any MediaLoading { interactor.mediaLoader }
    var owner: UserInfo? { content?.owner }
    var numberOfAlbums: Int { visibleAlbums.count }
    var hasAlbums: Bool { content?.albums.isEmpty == false }

    var emptyMessage: String? {
        guard let content = content, visibleAlbums.isEmpty else { return nil }
        return content.albums.isEmpty
            ? String(localized: "There are no albums yet.")
            : String(localized: "No albums match your search.")
    }

    var offlineNotice: String? {
        guard let date = content?.offlineCopyDate else { return nil }
        let saved = date.formatted(date: .abbreviated, time: .shortened)
        return String(localized: "You are offline. These albums were saved on \(saved).")
    }

    @Published private var state: ViewState = .idle
    private let albumsDidChange = PassthroughSubject<Void, Never>()
    private var content: AlbumsContent?
    /// The albums on screen. Every index the view passes in refers to this list.
    private var visibleAlbums: [Album] = []
    private var searchText = ""
    private var loadTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    private let interactor: AlbumsInteractorProtocol
    private let wireFrame: AlbumsWireFrameProtocol

    // MARK: - Lifecycle
    init(interactor: AlbumsInteractorProtocol, wireFrame: AlbumsWireFrameProtocol) {
        self.interactor = interactor
        self.wireFrame = wireFrame
        interactor.libraryDidChange
            .debounce(for: .milliseconds(200), scheduler: DispatchQueue.main)
            .sink { [weak self] in self?.reloadQuietly() }
            .store(in: &cancellables)
    }

    deinit {
        loadTask?.cancel()
    }

    // MARK: - AlbumsViewModelProtocol
    func load(isRefresh: Bool) {
        guard state != .loading else { return }
        state = .loading
        startLoading(isRefresh: isRefresh)
    }

    func album(at index: Int) -> Album {
        visibleAlbums[index]
    }

    func search(for text: String) {
        searchText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        updateVisibleAlbums()
    }

    func didSelectAlbum(at index: Int) {
        guard visibleAlbums.indices.contains(index) else { return }
        wireFrame.showPhotos(of: visibleAlbums[index])
    }

    // MARK: - Private methods
    /// Follows changes in the library without a loading indicator.
    private func reloadQuietly() {
        guard state != .loading else { return }
        startLoading(isRefresh: false)
    }

    private func startLoading(isRefresh: Bool) {
        loadTask?.cancel()
        loadTask = Task { [weak self, interactor] in
            do {
                let content = try await interactor.loadAlbums(isRefresh: isRefresh)
                try Task.checkCancellation()
                self?.show(content)
            } catch is CancellationError {
                return
            } catch {
                self?.state = .failed(ErrorMessage(error))
            }
        }
    }

    private func show(_ content: AlbumsContent) {
        self.content = content
        updateVisibleAlbums()
        state = .loaded
    }

    private func updateVisibleAlbums() {
        let albums = content?.albums ?? []
        visibleAlbums = searchText.isEmpty
            ? albums
            : albums.filter { $0.title.localizedStandardContains(searchText) }
        albumsDidChange.send()
    }
}
