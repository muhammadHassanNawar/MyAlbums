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
        private let switcher = LibrarySwitcherMock()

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

        @Test func deniedAccessLeadsToSettingsOrDemo() async throws {
            let (viewController, window) = try makeScreen(access: .denied)
            defer { window.close() }
            try await waitUntil { viewController.view.find(StateView.self) != nil }
            let titles = viewController.view.findAll(UIButton.self).compactMap { $0.configuration?.title }
            #expect(titles == ["Open Settings", "Explore the Demo"])

            try viewController.view.tapButton(titled: "Explore the Demo")
            #expect(switcher.source == .demo)
        }

        @Test func restrictedAccessOffersNoSettings() async throws {
            let (viewController, window) = try makeScreen(access: .restricted)
            defer { window.close() }
            try await waitUntil { viewController.view.find(StateView.self) != nil }
            let titles = viewController.view.findAll(UIButton.self).compactMap { $0.configuration?.title }
            #expect(titles == ["Explore the Demo"])
        }

        @Test func limitedAccessOffersToShareMorePhotos() async throws {
            let (viewController, window) = try makeScreen(access: .limited)
            defer { window.close() }
            try await waitUntil { viewController.view.find(BannerView.self) != nil }
            let titles = viewController.view.findAll(UIButton.self).compactMap { $0.configuration?.title }
            #expect(titles.contains("Choose More Photos"))
            #expect(viewController.view.findAll(AlbumCell.self).count == 2)
        }

        @Test func albumRowsOfferRenameAndDelete() async throws {
            let (viewController, window) = try makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.viewModel.numberOfAlbums == 2 }
            let tableView = try #require(viewController.tableView)
            let row = IndexPath(row: 0, section: AlbumsViewController.Section.albums.rawValue)
            let swipe = tableView.delegate?.tableView?(tableView, trailingSwipeActionsConfigurationForRowAt: row)
            #expect(swipe?.actions.map(\.title) == ["Delete Album", "Rename"])
        }

        @Test func undoBannerTakesChangeBack() async throws {
            let (viewController, window) = try makeScreen()
            defer { window.close() }
            try await waitUntil { viewController.viewModel.numberOfAlbums == 2 }

            viewController.viewModel.rename(viewController.viewModel.album(at: 0), to: "Summer")
            try await waitUntil {
                viewController.view.find(BannerView.self) != nil
                    && viewController.viewModel.album(at: 0).title == "Summer"
            }
            try viewController.view.tapButton(titled: "Undo")
            try await waitUntil { viewController.viewModel.album(at: 0).title == "Holiday" }
            #expect(viewController.view.find(BannerView.self) == nil)
        }

        private func makeScreen(access: LibraryAccess = .full) throws -> (AlbumsViewController, TestWindow) {
            let built = AlbumsModule.build(library: DemoAlbumLibrary.fixture(provider: provider, access: access),
                                           source: .photos,
                                           switcher: switcher)
            let viewController = try #require(built as? AlbumsViewController)
            let window = try TestWindow(showing: UINavigationController(rootViewController: viewController))
            return (viewController, window)
        }
    }
}
