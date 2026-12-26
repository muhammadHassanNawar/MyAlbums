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
    let source: LibrarySource

    var statePublisher: AnyPublisher<ViewState, Never> { $state.eraseToAnyPublisher() }
    var albumsDidChangePublisher: AnyPublisher<Void, Never> { albumsDidChange.eraseToAnyPublisher() }
    var undoPublisher: AnyPublisher<UndoableChange, Never> { editRunner.undoSubject.eraseToAnyPublisher() }
    var editErrorPublisher: AnyPublisher<ErrorMessage, Never> { editRunner.errorSubject.eraseToAnyPublisher() }
    var mediaLoader: any MediaLoading { interactor.mediaLoader }
    var access: LibraryAccess { interactor.access }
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
    private let editRunner = EditRunner()
    private var content: AlbumsContent?
    /// The albums on screen. Every index the view passes in refers to this list.
    private var visibleAlbums: [Album] = []
    private var searchText = ""
    /// The access the app had when it last loaded.
    private var loadedAccess: LibraryAccess?
    private var loadTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    private let interactor: AlbumsInteractorProtocol
    private let wireFrame: AlbumsWireFrameProtocol

    // MARK: - Lifecycle
    init(source: LibrarySource, interactor: AlbumsInteractorProtocol, wireFrame: AlbumsWireFrameProtocol) {
        self.source = source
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

    // MARK: - Reading
    func load(isRefresh: Bool) {
        guard state != .loading else { return }
        state = .loading
        startLoading(isRefresh: isRefresh)
    }

    func checkAccess() {
        guard let loadedAccess = loadedAccess, loadedAccess != interactor.access else { return }
        content = nil
        updateVisibleAlbums()
        load(isRefresh: false)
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

    // MARK: - Editing
    func createAlbum(title: String) {
        editRunner.run { [interactor] in
            try await interactor.createAlbum(title: title)
            return nil
        }
    }

    func rename(_ album: Album, to title: String) {
        editRunner.run { [interactor] in try await interactor.rename(album, to: title) }
    }

    func delete(_ album: Album) {
        editRunner.run { [interactor] in
            try await interactor.delete(album)
            return nil
        }
    }

    func add(_ items: [MediaItem], to album: Album) {
        editRunner.run { [interactor] in try await interactor.add(items, to: album) }
    }

    func undo(_ change: UndoableChange) {
        editRunner.undo(change)
    }

    // MARK: - Access and navigation
    func choosePhotosToShare() {
        wireFrame.showLimitedAccessPicker()
    }

    func openSettings() {
        wireFrame.openSettings()
    }

    func use(_ source: LibrarySource) {
        guard source != self.source else { return }
        wireFrame.use(source)
    }

    func showPrivacy() {
        wireFrame.showPrivacy()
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
                Diagnostics.log(error, while: "loading the albums")
                self?.loadedAccess = interactor.access
                self?.state = .failed(ErrorMessage(error))
            }
        }
    }

    private func show(_ content: AlbumsContent) {
        loadedAccess = interactor.access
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
