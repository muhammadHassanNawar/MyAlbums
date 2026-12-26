//
//  AlbumPhotosViewModel.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
final class AlbumPhotosViewModel: AlbumPhotosViewModelProtocol {
    // MARK: - Properties
    var title: String { album.title }
    var statePublisher: AnyPublisher<ViewState, Never> { $state.eraseToAnyPublisher() }
    var updatePublisher: AnyPublisher<GridUpdate, Never> { updateSubject.eraseToAnyPublisher() }
    var mediaLoader: any MediaLoading { interactor.mediaLoader }
    var supportsSearch: Bool { interactor.supportsSearch }
    var numberOfItems: Int { visibleItems.count }
    var hasItems: Bool { items?.isEmpty == false }

    var emptyMessage: String? {
        guard let items = items, visibleItems.isEmpty else { return nil }
        return items.isEmpty
            ? String(localized: "This album is empty.")
            : String(localized: "No photos match your search.")
    }

    @Published private var state: ViewState = .idle
    private let updateSubject = PassthroughSubject<GridUpdate, Never>()
    /// All the items of the album. Nil until they load for the first time.
    private var items: (any MediaList)?
    /// The items on screen. Every index the view passes in refers to this list.
    private var visibleItems: any MediaList = ArrayMediaList()
    private var searchText = ""
    private var loadTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    private let album: Album
    private let interactor: AlbumPhotosInteractorProtocol
    private let wireFrame: AlbumPhotosWireFrameProtocol

    // MARK: - Lifecycle
    init(album: Album, interactor: AlbumPhotosInteractorProtocol, wireFrame: AlbumPhotosWireFrameProtocol) {
        self.album = album
        self.interactor = interactor
        self.wireFrame = wireFrame
        interactor.libraryDidChange
            .sink { [weak self] change in self?.follow(change) }
            .store(in: &cancellables)
    }

    deinit {
        loadTask?.cancel()
    }

    // MARK: - AlbumPhotosViewModelProtocol
    func load() {
        guard state != .loading else { return }
        state = .loading
        loadTask = Task { [weak self, interactor, album] in
            do {
                let items = try await interactor.loadItems(inAlbumWithID: album.id)
                self?.show(items)
            } catch is CancellationError {
                self?.state = .idle
            } catch {
                self?.state = .failed(ErrorMessage(error))
            }
        }
    }

    func item(at index: Int) -> MediaItem {
        visibleItems.item(at: index)
    }

    func search(for text: String) {
        searchText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        updateVisibleItems()
    }

    func didSelectItem(at index: Int) {
        guard index < visibleItems.count else { return }
        wireFrame.showViewer(for: visibleItems, startingAt: index, albumID: album.id)
    }

    // MARK: - Private methods
    private func show(_ items: any MediaList) {
        self.items = items
        updateVisibleItems()
        state = .loaded
    }

    private func follow(_ change: any LibraryChange) {
        guard let items = items, let listChange = change.change(for: items, inAlbumWithID: album.id) else { return }
        if listChange.isAlbumDeleted {
            self.items = nil
            visibleItems = ArrayMediaList()
            updateSubject.send(.reload)
            state = .failed(ErrorMessage(LibraryError.albumNotFound))
            return
        }
        guard searchText.isEmpty, listChange.isIncremental else {
            self.items = listChange.list
            updateVisibleItems()
            return
        }
        updateSubject.send(.batch(listChange) { [weak self] in
            self?.items = listChange.list
            self?.visibleItems = listChange.list
        })
    }

    private func updateVisibleItems() {
        let all = items ?? ArrayMediaList()
        visibleItems = searchText.isEmpty ? all : ArrayMediaList(
            (0..<all.count).map(all.item).filter { $0.title?.localizedStandardContains(searchText) == true })
        updateSubject.send(.reload)
    }
}
