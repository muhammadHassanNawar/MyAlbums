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

    func loadItems(inAlbumWithID albumID: String) async throws -> any MediaList
}

@MainActor
final class AlbumPhotosInteractor: AlbumPhotosInteractorProtocol {
    private let library: any AlbumLibrary

    init(library: any AlbumLibrary) {
        self.library = library
    }

    var mediaLoader: any MediaLoading { library.mediaLoader }
    var supportsSearch: Bool { library.supportsItemSearch }
    var libraryDidChange: AnyPublisher<any LibraryChange, Never> { library.changes }

    func loadItems(inAlbumWithID albumID: String) async throws -> any MediaList {
        try await library.loadItems(inAlbumWithID: albumID)
    }
}
