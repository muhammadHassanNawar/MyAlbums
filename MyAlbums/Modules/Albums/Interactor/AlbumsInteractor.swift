//
//  AlbumsInteractor.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
protocol AlbumsInteractorProtocol: AnyObject {
    var access: LibraryAccess { get }
    var mediaLoader: any MediaLoading { get }
    /// Fires when albums may have changed, inside or outside the app.
    var libraryDidChange: AnyPublisher<Void, Never> { get }

    func loadAlbums(isRefresh: Bool) async throws -> AlbumsContent

    func createAlbum(title: String) async throws
    func rename(_ album: Album, to title: String) async throws -> UndoableChange
    func delete(_ album: Album) async throws
    func add(_ items: [MediaItem], to album: Album) async throws -> UndoableChange
}

/// Loads and edits albums.
@MainActor
final class AlbumsInteractor: AlbumsInteractorProtocol {
    private let library: any AlbumLibrary

    init(library: any AlbumLibrary) {
        self.library = library
    }

    var access: LibraryAccess { library.access }
    var mediaLoader: any MediaLoading { library.mediaLoader }
    var libraryDidChange: AnyPublisher<Void, Never> { library.changes.map { _ in }.eraseToAnyPublisher() }

    func loadAlbums(isRefresh: Bool) async throws -> AlbumsContent {
        // A source that was chosen before the user answered the system's question.
        if library.access == .notDetermined { _ = await library.requestAccess() }
        guard library.access.allowsReading else { throw LibraryError.accessDenied }
        return try await library.loadAlbums(isRefresh: isRefresh)
    }

    // MARK: - Editing
    func createAlbum(title: String) async throws {
        try await library.createAlbum(title: try validated(title))
    }

    func rename(_ album: Album, to title: String) async throws -> UndoableChange {
        try await library.renameAlbum(withID: album.id, to: try validated(title))
        return UndoableChange(message: String(localized: "Album renamed")) { [library] in
            try await library.renameAlbum(withID: album.id, to: album.title)
        }
    }

    func delete(_ album: Album) async throws {
        try await library.deleteAlbum(withID: album.id)
    }

    func add(_ items: [MediaItem], to album: Album) async throws -> UndoableChange {
        try await library.addNewItems(items, to: album)
    }

    private func validated(_ title: String) throws -> String {
        let title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { throw LibraryError.emptyTitle }
        return title
    }
}
