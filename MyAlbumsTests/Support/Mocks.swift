//
//  Mocks.swift
//  MyAlbumsTests
//

import Combine
import Foundation
import UIKit
@testable import MyAlbums

struct TestError: LocalizedError {
    var errorDescription: String? { "Test error" }
    var failureReason: String? { "Test reason" }
    var recoverySuggestion: String? { "Test suggestion" }
}

/// Gives the demo library content without a network.
final class DemoContentProviderMock: DemoContentProviding, @unchecked Sendable {
    var result: Result<DemoContent, Error>
    var isOfflineCopy = false
    private(set) var loadCount = 0

    init(_ content: DemoContent = .fixture()) {
        result = .success(content)
    }

    func loadContent(isRefresh: Bool) async throws -> (content: DemoContent, isOfflineCopy: Bool) {
        loadCount += 1
        return (try result.get(), isOfflineCopy)
    }
}

/// Draws images instead of downloading them, and can act out slow and failing downloads.
@MainActor
final class MediaLoaderMock: MediaLoading {
    enum Behavior {
        case succeeds
        case fails(Error)
        /// Reports progress and then never finishes.
        case hangs
    }

    var behavior = Behavior.succeeds
    private(set) var preparedContentIDs: [String] = []
    private(set) var requestedPixels: [CGFloat] = []
    private(set) var isDownloadStopped = false

    func loadThumbnail(for item: MediaItem,
                       pixels: CGFloat,
                       completion: @escaping @MainActor (UIImage?) -> Void) -> AnyCancellable {
        requestedPixels.append(pixels)
        completion(UIImage(systemName: "photo"))
        return AnyCancellable {}
    }

    func startPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {}
    func stopPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {}

    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error> {
        AsyncThrowingStream { continuation in
            switch behavior {
            case .succeeds:
                continuation.yield(.content(.image(UIImage(systemName: "photo") ?? UIImage())))
                continuation.finish()
            case .fails(let error):
                continuation.finish(throwing: error)
            case .hangs:
                continuation.yield(.progress(0.4))
                continuation.onTermination = { [weak self] _ in
                    Task { @MainActor in self?.isDownloadStopped = true }
                }
            }
        }
    }

    func prepareContent(for item: MediaItem) {
        preparedContentIDs.append(item.id)
    }

    func exportFile(for item: MediaItem) async throws -> URL {
        if case .fails(let error) = behavior { throw error }
        return URL(fileURLWithPath: "/tmp/\(item.id).jpg")
    }
}

@MainActor
final class AlbumsWireFrameMock: AlbumsWireFrameProtocol {
    private(set) var shownAlbums: [Album] = []

    func showPhotos(of album: Album) { shownAlbums.append(album) }
}

@MainActor
final class AlbumPhotosWireFrameMock: AlbumPhotosWireFrameProtocol {
    private(set) var shownItems: [MediaItem] = []

    func showViewer(for items: any MediaList, startingAt index: Int, albumID: String) {
        shownItems.append(items.item(at: index))
    }
}

@MainActor
final class PhotoViewerWireFrameMock: PhotoViewerWireFrameProtocol {
    private(set) var sharedURLs: [URL] = []
    private(set) var closeCount = 0

    func showShareSheet(for fileURL: URL) { sharedURLs.append(fileURL) }
    func close() { closeCount += 1 }
}
