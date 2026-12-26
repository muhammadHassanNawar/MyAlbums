//
//  PhotoViewerTests.swift
//  MyAlbumsTests
//

import Combine
import Foundation
import Testing
import UIKit
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct PhotoViewerViewModelTests {
        private let library: DemoAlbumLibrary
        private let mediaLoader = MediaLoaderMock()
        private let wireFrame = PhotoViewerWireFrameMock()

        init() {
            library = DemoAlbumLibrary.fixture(mediaLoader: mediaLoader)
        }

        @Test func neighborsAreAvailableAndPrepared() async throws {
            let viewModel = try await makeViewModel(startIndex: 1)
            let current = try #require(viewModel.currentItem)

            #expect(viewModel.item(before: current)?.id == "11")
            #expect(viewModel.item(after: current)?.id == "13")
            viewModel.didShow(current)
            #expect(mediaLoader.preparedContentIDs == ["11", "13"])
        }

        @Test func firstAndLastPhotoHaveOneNeighbor() async throws {
            let viewModel = try await makeViewModel(startIndex: 0)
            let first = try #require(viewModel.currentItem)
            #expect(viewModel.item(before: first) == nil)
            #expect(viewModel.item(after: first)?.id == "12")
        }

        @Test func deletedPhotoIsReplacedByTheNextOne() async throws {
            let viewModel = try await makeViewModel(startIndex: 1)
            try await library.removeItems(withIDs: ["12"], fromAlbumWithID: "1")
            #expect(viewModel.currentItem?.id == "13")
        }

        @Test func deletingOtherPhotosKeepsTheCurrentOne() async throws {
            let viewModel = try await makeViewModel(startIndex: 2)
            try await library.removeItems(withIDs: ["11"], fromAlbumWithID: "1")
            #expect(viewModel.currentItem?.id == "13")
        }

        @Test func viewerClosesWhenNothingIsLeft() async throws {
            let viewModel = try await makeViewModel(startIndex: 0)
            try await library.removeItems(withIDs: ["11", "12", "13"], fromAlbumWithID: "1")
            #expect(wireFrame.closeCount == 1)
            _ = viewModel
        }

        @Test func sharesTheFileAndNotTheAddress() async throws {
            let viewModel = try await makeViewModel(startIndex: 0)
            viewModel.share()
            try await waitUntil { !wireFrame.sharedURLs.isEmpty }
            #expect(wireFrame.sharedURLs.first?.isFileURL == true)
        }

        @Test func failedShareIsReported() async throws {
            mediaLoader.behavior = .fails(LibraryError.cloudUnavailable)
            let viewModel = try await makeViewModel(startIndex: 0)
            var messages: [ErrorMessage] = []
            let cancellable = viewModel.errorPublisher.sink { messages.append($0) }
            viewModel.share()
            try await waitUntil { !messages.isEmpty }
            cancellable.cancel()
            #expect(messages == [ErrorMessage(LibraryError.cloudUnavailable)])
        }

        private func makeViewModel(startIndex: Int) async throws -> PhotoViewerViewModel {
            _ = try await library.loadAlbums(isRefresh: false)
            return PhotoViewerViewModel(items: try await library.loadItems(inAlbumWithID: "1"),
                                        startIndex: startIndex,
                                        albumID: "1",
                                        interactor: PhotoViewerInteractor(library: library),
                                        wireFrame: wireFrame)
        }
    }

    @MainActor
    struct MediaPageViewControllerTests {
        private let mediaLoader = MediaLoaderMock()

        @Test func failedDownloadCanBeRetried() async throws {
            mediaLoader.behavior = .fails(LibraryError.cloudUnavailable)
            let page = makePage()
            let window = try TestWindow(showing: page)
            defer { window.close() }
            try await waitUntil { page.view.find(StateView.self) != nil }

            mediaLoader.behavior = .succeeds
            try page.view.tapButton(titled: "Try Again")

            try await waitUntil { page.view.find(ZoomableImageView.self)?.imageView.image != nil }
            #expect(page.view.find(StateView.self) == nil)
        }

        @Test func downloadCanBeCancelled() async throws {
            mediaLoader.behavior = .hangs
            let page = makePage()
            let window = try TestWindow(showing: page)
            defer { window.close() }
            try await waitUntil { page.view.find(DownloadProgressView.self) != nil }

            try page.view.tapButton(titled: "Cancel Download")

            try await waitUntil { mediaLoader.isDownloadStopped }
            #expect(page.view.find(DownloadProgressView.self) == nil)
            #expect(page.view.find(BannerView.self) != nil)
        }

        private func makePage() -> MediaPageViewController {
            let item = MediaItem(id: "1", kind: .photo)
            return MediaPageViewController(item: item) { [mediaLoader] in mediaLoader.content(for: item) }
        }
    }
}

@MainActor
private extension PhotoViewerViewModel {
    var currentItem: MediaItem? {
        var item: MediaItem?
        currentItemPublisher.sink { item = $0 }.cancel()
        return item
    }
}
