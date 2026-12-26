//
//  AlbumsInteractor.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
protocol AlbumsInteractorProtocol: AnyObject {
    var mediaLoader: any MediaLoading { get }
    /// Fires when albums may have changed, inside or outside the app.
    var libraryDidChange: AnyPublisher<Void, Never> { get }

    func loadAlbums(isRefresh: Bool) async throws -> AlbumsContent
}

@MainActor
final class AlbumsInteractor: AlbumsInteractorProtocol {
    private let library: any AlbumLibrary

    init(library: any AlbumLibrary) {
        self.library = library
    }

    var mediaLoader: any MediaLoading { library.mediaLoader }
    var libraryDidChange: AnyPublisher<Void, Never> { library.changes.map { _ in }.eraseToAnyPublisher() }

    func loadAlbums(isRefresh: Bool) async throws -> AlbumsContent {
        try await library.loadAlbums(isRefresh: isRefresh)
    }
}
