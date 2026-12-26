//
//  AlbumPhotosViewModel.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Combine
import Foundation

@MainActor
final class AlbumPhotosViewModel: AlbumPhotosViewModelProtocol {
    // MARK: - Properties
    var title: String { album.title }
    var statePublisher: AnyPublisher<ViewState, Never> { $state.eraseToAnyPublisher() }
    var photosDidChangePublisher: AnyPublisher<Void, Never> { photosDidChange.eraseToAnyPublisher() }
    var numberOfPhotos: Int { visiblePhotos.count }
    var hasPhotos: Bool { photos?.isEmpty == false }
    var emptyMessage: String? {
        guard let photos = photos, visiblePhotos.isEmpty else { return nil }
        return photos.isEmpty
            ? String(localized: "This album has no photos.")
            : String(localized: "No photos match your search.")
    }

    @Published private var state: ViewState = .idle
    private let photosDidChange = PassthroughSubject<Void, Never>()
    /// All the photos of the album. Nil until they load for the first time.
    private var photos: [Photo]?
    /// The photos on screen. Every index the view passes in refers to this list.
    private var visiblePhotos: [Photo] = []
    private var searchText = ""
    private var loadTask: Task<Void, Never>?

    private let album: Album
    private let interactor: AlbumPhotosInteractorProtocol
    private let wireFrame: AlbumPhotosWireFrameProtocol

    // MARK: - Lifecycle
    init(album: Album, interactor: AlbumPhotosInteractorProtocol, wireFrame: AlbumPhotosWireFrameProtocol) {
        self.album = album
        self.interactor = interactor
        self.wireFrame = wireFrame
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
                let photos = try await interactor.loadPhotos(albumID: album.id)
                self?.show(photos)
            } catch is CancellationError {
                self?.state = .idle
            } catch {
                self?.state = .failed(ErrorMessage(error))
            }
        }
    }

    func photo(at index: Int) -> Photo {
        visiblePhotos[index]
    }

    func search(for text: String) {
        searchText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        updateVisiblePhotos()
    }

    func didSelectPhoto(at index: Int) {
        guard visiblePhotos.indices.contains(index) else { return }
        wireFrame.showDetails(of: visiblePhotos[index])
    }

    // MARK: - Private methods
    private func show(_ photos: [Photo]) {
        self.photos = photos
        updateVisiblePhotos()
        state = .loaded
    }

    private func updateVisiblePhotos() {
        let photos = self.photos ?? []
        visiblePhotos = searchText.isEmpty
            ? photos
            : photos.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        photosDidChange.send()
    }
}
