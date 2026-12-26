//
//  PhotoViewerInteractor.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
protocol PhotoViewerInteractorProtocol: AnyObject {
    var libraryDidChange: AnyPublisher<any LibraryChange, Never> { get }

    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error>
    func prepareContent(for item: MediaItem)
    func exportFile(for item: MediaItem) async throws -> URL
}

@MainActor
final class PhotoViewerInteractor: PhotoViewerInteractorProtocol {
    private let library: any AlbumLibrary

    init(library: any AlbumLibrary) {
        self.library = library
    }

    var libraryDidChange: AnyPublisher<any LibraryChange, Never> { library.changes }

    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error> {
        library.mediaLoader.content(for: item)
    }

    func prepareContent(for item: MediaItem) {
        library.mediaLoader.prepareContent(for: item)
    }

    func exportFile(for item: MediaItem) async throws -> URL {
        try await library.mediaLoader.exportFile(for: item)
    }
}
