//
//  AlbumPhotosViewControllerTests.swift
//  MyAlbumsTests
//

import Foundation
import Testing
import UIKit
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct AlbumPhotosViewControllerTests {
        private let library: DemoAlbumLibrary
        private let mediaLoader = MediaLoaderMock()

        init() {
            library = DemoAlbumLibrary.fixture(mediaLoader: mediaLoader)
        }

        @Test func showsPhotosInTheRightSize() async throws {
            let (viewController, window) = try await makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.view.findAll(MediaCell.self).count == 3 }

            let cell = try #require(viewController.view.find(MediaCell.self))
            #expect(cell.accessibilityLabel == "Photo, Red Sunset")
            let expected = cell.bounds.width * viewController.traitCollection.displayScale
            #expect(mediaLoader.requestedPixels.allSatisfy { abs($0 - expected) < 1 })
        }

        @Test func showsEmptyState() async throws {
            let (viewController, window) = try await makeScreen(albumIndex: 1)
            defer { window.close() }
            try await waitUntil { viewController.view.find(EmptyLabel.self) != nil }
        }

        @Test func showsErrorForDeletedAlbum() async throws {
            let (viewController, window) = try await makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.view.findAll(MediaCell.self).count == 3 }
            try await library.deleteAlbum(withID: "1")
            try await waitUntil { viewController.view.find(StateView.self) != nil }
        }

        @Test func followsChangesWhileOnScreen() async throws {
            let (viewController, window) = try await makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.view.findAll(MediaCell.self).count == 3 }

            try await library.removeItems(withIDs: ["11", "13"], fromAlbumWithID: "1")
            try await waitUntil { viewController.collectionView.visibleCells.count == 1 }
            try await library.addItems(withIDs: ["11"], toAlbumWithID: "1", at: IndexSet(integer: 0))
            try await waitUntil { viewController.collectionView.visibleCells.count == 2 }

            #expect(viewController.viewModel.item(at: 0).id == "11")
        }

        private func makeScreen(albumIndex: Int = 0) async throws -> (AlbumPhotosViewController, TestWindow) {
            let album = try await library.loadAlbums(isRefresh: false).albums[albumIndex]
            let built = AlbumPhotosModule.build(album: album, library: library)
            let viewController = try #require(built as? AlbumPhotosViewController)
            let window = try TestWindow(showing: UINavigationController(rootViewController: viewController))
            return (viewController, window)
        }
    }

    struct GridLayoutTests {
        @Test func columnsAdaptToWidth() {
            #expect(GridLayout(width: 320).columns == 3)
            #expect(GridLayout(width: 402).columns == 3)
            #expect(GridLayout(width: 874).columns == 6)
            #expect(GridLayout(width: 1366).columns == 10)
        }

        @Test func cellsNeverExceedWidth() {
            for width in stride(from: CGFloat(320), through: 1366, by: 7) {
                let layout = GridLayout(width: width)
                let total = layout.side * CGFloat(layout.columns) + GridLayout.spacing * CGFloat(layout.columns - 1)
                #expect(total <= width)
            }
        }
    }
}
