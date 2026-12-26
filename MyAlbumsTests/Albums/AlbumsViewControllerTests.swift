//
//  AlbumsViewControllerTests.swift
//  MyAlbumsTests
//

import Foundation
import Testing
import UIKit
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct AlbumsViewControllerTests {
        private let provider = DemoContentProviderMock()

        @Test func showsLoadingThenContent() async throws {
            let (viewController, window) = try makeScreen()
            defer { window.close() }
            #expect(viewController.view.find(UIActivityIndicatorView.self)?.isAnimating == true)

            try await waitUntil { viewController.view.findAll(AlbumCell.self).count == 2 }

            // Subviews are in no particular order.
            let cell = try #require(viewController.view.findAll(AlbumCell.self)
                .first { $0.accessibilityLabel == "Holiday" })
            #expect(cell.accessibilityValue == "3 items")
            #expect(viewController.view.find(OwnerCell.self) != nil)
            #expect(viewController.view.find(StateView.self) == nil)
        }

        @Test func showsEmptyState() async throws {
            let content = DemoContent.fixture()
            provider.result = .success(DemoContent(owner: content.owner, albums: [], savedAt: content.savedAt))
            let (viewController, window) = try makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.view.find(EmptyLabel.self) != nil }
        }

        @Test func errorCanBeRetried() async throws {
            provider.result = .failure(NetworkError.offline)
            let (viewController, window) = try makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.view.find(StateView.self) != nil }
            let texts = viewController.view.findAll(UILabel.self).compactMap(\.text)
            #expect(texts.contains("No internet connection"))

            provider.result = .success(.fixture())
            try viewController.view.tapButton(titled: "Try Again")

            try await waitUntil { viewController.view.findAll(AlbumCell.self).count == 2 }
            #expect(viewController.view.find(StateView.self) == nil)
        }

        @Test func failedRefreshKeepsContentAndShowsBanner() async throws {
            let (viewController, window) = try makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.view.findAll(AlbumCell.self).count == 2 }

            provider.result = .failure(NetworkError.timeout)
            viewController.viewModel.load(isRefresh: true)

            try await waitUntil { viewController.view.find(BannerView.self) != nil }
            #expect(viewController.view.find(StateView.self) == nil)
            #expect(viewController.view.findAll(AlbumCell.self).count == 2)
        }

        private func makeScreen() throws -> (AlbumsViewController, TestWindow) {
            let built = AlbumsModule.build(library: DemoAlbumLibrary.fixture(provider: provider))
            let viewController = try #require(built as? AlbumsViewController)
            let window = try TestWindow(showing: UINavigationController(rootViewController: viewController))
            return (viewController, window)
        }
    }
}
