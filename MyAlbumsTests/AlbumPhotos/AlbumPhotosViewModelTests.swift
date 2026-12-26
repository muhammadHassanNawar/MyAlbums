//
//  AlbumPhotosViewModelTests.swift
//  MyAlbumsTests
//

import Combine
import Foundation
import Testing
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct AlbumPhotosViewModelTests {
        private let library = DemoAlbumLibrary.fixture()
        private let wireFrame = AlbumPhotosWireFrameMock()

        @Test func searchIgnoresCaseAndSurroundingSpaces() async throws {
            let viewModel = try await makeLoadedViewModel()
            viewModel.search(for: "  SUNSET ")
            #expect(viewModel.numberOfItems == 2)
            #expect(viewModel.item(at: 1).title == "sunset at sea")
        }

        /// The index refers to the search results, not to all the photos.
        @Test func selectingSearchResultOpensThatPhoto() async throws {
            let viewModel = try await makeLoadedViewModel()
            viewModel.search(for: "lake")
            viewModel.didSelectItem(at: 0)
            #expect(wireFrame.shownItems.map(\.title) == ["Blue lake"])
        }

        @Test func clearingSearchShowsAllPhotos() async throws {
            let viewModel = try await makeLoadedViewModel()
            viewModel.search(for: "nothing like this")
            #expect(viewModel.emptyMessage == "No photos match your search.")
            viewModel.search(for: "")
            #expect(viewModel.emptyMessage == nil)
            #expect(viewModel.numberOfItems == 3)
        }

        @Test func emptyAlbumIsExplained() async throws {
            let viewModel = try await makeLoadedViewModel(albumIndex: 1)
            #expect(viewModel.emptyMessage == "This album is empty.")
        }

        @Test func removedPhotoIsReportedAsBatch() async throws {
            let viewModel = try await makeLoadedViewModel()
            var changes: [MediaListChange] = []
            let cancellable = viewModel.updatePublisher.sink { update in
                guard case .batch(let change, let apply) = update else { return }
                #expect(viewModel.numberOfItems == 3, "The count may only change inside the batch")
                apply()
                changes.append(change)
            }
            try await library.removeItems(withIDs: ["12"], fromAlbumWithID: "1")
            cancellable.cancel()

            #expect(changes.map(\.removed) == [IndexSet(integer: 1)])
            #expect(viewModel.numberOfItems == 2)
        }

        @Test func deletedAlbumIsExplained() async throws {
            let viewModel = try await makeLoadedViewModel()
            try await library.deleteAlbum(withID: "1")
            #expect(viewModel.statePublisher.latest == .failed(ErrorMessage(LibraryError.albumNotFound)))
            #expect(viewModel.numberOfItems == 0)
        }

        /// Closing the screen before the photos arrive must be safe and must not leak.
        @Test func closingScreenWhileLoadingReleasesViewModel() async throws {
            let album = try await library.loadAlbums(isRefresh: false).albums[0]
            var viewModel: AlbumPhotosViewModel? = makeViewModel(for: album)
            weak var weakViewModel: AlbumPhotosViewModel?
            weakViewModel = viewModel
            viewModel?.load()
            viewModel = nil
            #expect(weakViewModel == nil)
        }

        private func makeViewModel(for album: Album) -> AlbumPhotosViewModel {
            AlbumPhotosViewModel(content: .album(album),
                                 interactor: AlbumPhotosInteractor(library: library),
                                 wireFrame: wireFrame)
        }

        private func makeLoadedViewModel(albumIndex: Int = 0) async throws -> AlbumPhotosViewModel {
            let album = try await library.loadAlbums(isRefresh: false).albums[albumIndex]
            let viewModel = makeViewModel(for: album)
            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .loaded }
            return viewModel
        }
    }
}
