//
//  AlbumPhotosInteractor.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
protocol AlbumPhotosInteractorProtocol: AnyObject {
    var mediaLoader: any MediaLoading { get }
    var supportsSearch: Bool { get }
    var libraryDidChange: AnyPublisher<any LibraryChange, Never> { get }

    func loadItems(from content: AlbumPhotosContent) async throws -> any MediaList
    func add(_ items: [MediaItem], to album: Album) async throws -> UndoableChange
    func remove(_ items: [MediaItem], from album: Album) async throws -> UndoableChange
    func move(_ item: MediaItem, to index: Int, in album: Album) async throws -> UndoableChange
}

/// What the grid shows.
enum AlbumPhotosContent {
    case album(Album)
    /// Everything in the library, to choose what to add to an album.
    case everything(addingTo: Album)

    var album: Album {
        switch self {
        case .album(let album), .everything(let album): return album
        }
    }
}

/// Loads and edits the items of one album.
@MainActor
final class AlbumPhotosInteractor: AlbumPhotosInteractorProtocol {
    private let library: any AlbumLibrary

    init(library: any AlbumLibrary) {
        self.library = library
    }

    var mediaLoader: any MediaLoading { library.mediaLoader }
    var supportsSearch: Bool { library.supportsItemSearch }
    var libraryDidChange: AnyPublisher<any LibraryChange, Never> { library.changes }

    func loadItems(from content: AlbumPhotosContent) async throws -> any MediaList {
        switch content {
        case .album(let album): return try await library.loadItems(inAlbumWithID: album.id)
        case .everything: return try await library.loadAllItems()
        }
    }

    // MARK: - Editing
    func add(_ items: [MediaItem], to album: Album) async throws -> UndoableChange {
        try await library.addNewItems(items, to: album)
    }

    func remove(_ items: [MediaItem], from album: Album) async throws -> UndoableChange {
        let list = try await library.loadItems(inAlbumWithID: album.id)
        // Remembers the places, so that Undo restores the order as well.
        let places = items.compactMap { item in list.index(ofItemWithID: item.id).map { (id: item.id, index: $0) } }
            .sorted { $0.index < $1.index }
        try await library.removeItems(withIDs: places.map(\.id), fromAlbumWithID: album.id)
        return UndoableChange(message: String(localized: "\(places.count) items removed")) { [library] in
            try await library.addItems(withIDs: places.map(\.id),
                                       toAlbumWithID: album.id,
                                       at: IndexSet(places.map(\.index)))
        }
    }

    func move(_ item: MediaItem, to index: Int, in album: Album) async throws -> UndoableChange {
        let list = try await library.loadItems(inAlbumWithID: album.id)
        guard let oldIndex = list.index(ofItemWithID: item.id) else { throw LibraryError.itemNotFound }
        try await library.moveItem(withID: item.id, to: index, inAlbumWithID: album.id)
        return UndoableChange(message: String(localized: "Photo moved")) { [library] in
            try await library.moveItem(withID: item.id, to: oldIndex, inAlbumWithID: album.id)
        }
    }
}
