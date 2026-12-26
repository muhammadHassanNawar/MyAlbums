//
//  AlbumsViewModelTests.swift
//  MyAlbumsTests
//

import Foundation
import Testing
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct AlbumsViewModelTests {
        private let provider = DemoContentProviderMock()
        private let wireFrame = AlbumsWireFrameMock()
        private let library: DemoAlbumLibrary
        private let viewModel: AlbumsViewModel

        init() {
            library = DemoAlbumLibrary.fixture(provider: provider)
            viewModel = AlbumsViewModel(source: .photos,
                                        interactor: AlbumsInteractor(library: library),
                                        wireFrame: wireFrame)
        }

        @Test func loadShowsOwnerAndAlbums() async throws {
            try await load()

            #expect(viewModel.owner?.name == "Leanne Graham")
            #expect(viewModel.numberOfAlbums == 2)
            #expect(viewModel.album(at: 0).itemCount == 3)
            #expect(viewModel.album(at: 0).cover?.id == "11")
            #expect(viewModel.album(at: 1).cover == nil)
            #expect(viewModel.offlineNotice == nil)
        }

        @Test func failedLoadCanBeRetried() async throws {
            provider.result = .failure(TestError())
            viewModel.load(isRefresh: false)
            try await waitUntil { viewModel.statePublisher.latest == .failed(ErrorMessage(TestError())) }
            #expect(viewModel.hasAlbums == false)

            provider.result = .success(.fixture())
            try await load()
            #expect(viewModel.numberOfAlbums == 2)
        }

        @Test func offlineCopyIsAnnounced() async throws {
            provider.isOfflineCopy = true
            try await load()
            #expect(viewModel.offlineNotice?.contains("offline") == true)
        }

        @Test func searchFiltersAlbumsAndExplainsNoResults() async throws {
            try await load()

            viewModel.search(for: " HOLI ")
            #expect(viewModel.numberOfAlbums == 1)
            viewModel.didSelectAlbum(at: 0)
            viewModel.didSelectAlbum(at: 5)
            #expect(wireFrame.shownAlbums.map(\.title) == ["Holiday"])

            viewModel.search(for: "nothing like this")
            #expect(viewModel.emptyMessage == "No albums match your search.")
        }

        @Test func emptyLibraryIsExplainedOnlyAfterLoading() async throws {
            let content = DemoContent.fixture()
            provider.result = .success(DemoContent(owner: content.owner, albums: [], savedAt: content.savedAt))
            #expect(viewModel.emptyMessage == nil)
            try await load()
            #expect(viewModel.emptyMessage == "There are no albums yet.")
        }

        @Test func libraryChangesAppearWithoutLoadingAgain() async throws {
            try await load()
            try await library.createAlbum(title: "New")
            try await waitUntil { viewModel.numberOfAlbums == 3 }
            #expect(viewModel.album(at: 0).title == "New")
        }

        private func load() async throws {
            viewModel.load(isRefresh: false)
            try await waitUntil { viewModel.statePublisher.latest == .loaded }
        }
    }
}
