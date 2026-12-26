//
//  AlbumPhotosViewModel.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
final class AlbumPhotosViewModel: AlbumPhotosViewModelProtocol {
    // MARK: - Properties
    var titlePublisher: AnyPublisher<String, Never> { $title.eraseToAnyPublisher() }
    var statePublisher: AnyPublisher<ViewState, Never> { $state.eraseToAnyPublisher() }
    var updatePublisher: AnyPublisher<GridUpdate, Never> { updateSubject.eraseToAnyPublisher() }
    var undoPublisher: AnyPublisher<UndoableChange, Never> { editRunner.undoSubject.eraseToAnyPublisher() }
    var editErrorPublisher: AnyPublisher<ErrorMessage, Never> { editRunner.errorSubject.eraseToAnyPublisher() }
    var mediaLoader: any MediaLoading { interactor.mediaLoader }
    var supportsSearch: Bool { interactor.supportsSearch }
    var capabilities: AlbumCapabilities { isPicker ? [] : content.album.capabilities }
    var canReorder: Bool { capabilities.contains(.reorder) && searchText.isEmpty }
    var numberOfItems: Int { visibleItems.count }
    var hasItems: Bool { items?.isEmpty == false }

    var isPicker: Bool {
        if case .everything = content { return true }
        return false
    }

    var emptyMessage: String? {
        guard let items = items, visibleItems.isEmpty else { return nil }
        guard items.isEmpty else { return String(localized: "No photos match your search.") }
        return isPicker ? String(localized: "There are no photos to add.") : String(localized: "This album is empty.")
    }

    @Published private var state: ViewState = .idle
    @Published private var title: String
    private let updateSubject = PassthroughSubject<GridUpdate, Never>()
    private let editRunner = EditRunner()
    /// All the items of the album. Nil until they load for the first time.
    private var items: (any MediaList)?
    /// The items on screen. Every index the view passes in refers to this list.
    private var visibleItems: any MediaList = ArrayMediaList()
    private var searchText = ""
    private var loadTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    private let content: AlbumPhotosContent
    private let interactor: AlbumPhotosInteractorProtocol
    private let wireFrame: AlbumPhotosWireFrameProtocol

    // MARK: - Lifecycle
    init(content: AlbumPhotosContent,
         interactor: AlbumPhotosInteractorProtocol,
         wireFrame: AlbumPhotosWireFrameProtocol) {
        self.content = content
        self.interactor = interactor
        self.wireFrame = wireFrame
        title = content.album.title
        if isPicker {
            title = String(localized: "Add Photos")
        } else {
            interactor.libraryDidChange
                .sink { [weak self] change in self?.follow(change) }
                .store(in: &cancellables)
        }
    }

    deinit {
        loadTask?.cancel()
    }

    // MARK: - Reading
    func load() {
        guard state != .loading else { return }
        state = .loading
        loadTask = Task { [weak self, interactor, content] in
            do {
                let items = try await interactor.loadItems(from: content)
                self?.show(items)
            } catch is CancellationError {
                self?.state = .idle
            } catch {
                Diagnostics.log(error, while: "loading an album")
                self?.state = .failed(ErrorMessage(error))
            }
        }
    }

    func item(at index: Int) -> MediaItem {
        visibleItems.item(at: index)
    }

    func search(for text: String) {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text != searchText else { return }
        searchText = text
        updateVisibleItems()
    }

    func didSelectItem(at index: Int) {
        guard index < visibleItems.count else { return }
        wireFrame.showViewer(for: visibleItems, startingAt: index, albumID: content.album.id)
    }

    // MARK: - Editing
    func addPhotos() {
        let album = content.album
        wireFrame.showPicker(for: album) { [editRunner, interactor] items in
            editRunner.run { try await interactor.add(items, to: album) }
        }
    }

    func removeItems(at indexes: [Int]) {
        let removed = items(at: indexes)
        guard !removed.isEmpty else { return }
        editRunner.run { [interactor, content] in try await interactor.remove(removed, from: content.album) }
    }

    func moveItem(at index: Int, to newIndex: Int) {
        let indexes = 0..<visibleItems.count
        guard canReorder, index != newIndex, indexes.contains(index), indexes.contains(newIndex) else { return }
        let moved = item(at: index)
        editRunner.run { [interactor, content] in
            try await interactor.move(moved, to: newIndex, in: content.album)
        }
    }

    func undo(_ change: UndoableChange) {
        editRunner.undo(change)
    }

    func finishPicking(at indexes: [Int]?) {
        wireFrame.finishPicking(indexes.map { items(at: $0) })
    }

    // MARK: - Private methods
    private func items(at indexes: [Int]) -> [MediaItem] {
        indexes.filter { $0 < visibleItems.count }.map(item)
    }

    private func show(_ items: any MediaList) {
        self.items = items
        updateVisibleItems()
        state = .loaded
    }

    private func follow(_ change: any LibraryChange) {
        let albumID = content.album.id
        if let newTitle = change.title(ofAlbumWithID: albumID), newTitle != title { title = newTitle }
        guard let items = items, let listChange = change.change(for: items, inAlbumWithID: albumID) else { return }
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
