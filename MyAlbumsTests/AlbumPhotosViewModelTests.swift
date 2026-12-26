//
//  AlbumPhotosViewModelTests.swift
//  MyAlbumsTests
//

import Testing
import Foundation
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct AlbumPhotosViewModelTests {
        private typealias SUT = (AlbumPhotosViewModel, AlbumPhotosInteractorMock, AlbumPhotosWireFrameMock)

        private let photos = [Photo.fixture(title: "Red Sunset"),
                              Photo.fixture(title: "Blue lake"),
                              Photo.fixture(title: "sunset at sea")]

        @Test func searchIgnoresCaseAndSurroundingSpaces() async throws {
            let (viewModel, _, _) = try await makeLoadedSUT()

            viewModel.search(for: "  SUNSET ")

            #expect(viewModel.numberOfPhotos == 2)
            #expect(viewModel.photo(at: 1) == photos[2])
        }

        /// The index refers to the search results, not to the full list of photos.
        @Test func selectingSearchResultOpensThatPhoto() async throws {
            let (viewModel, _, wireFrame) = try await makeLoadedSUT()
            viewModel.search(for: "lake")

            viewModel.didSelectPhoto(at: 0)

            #expect(wireFrame.shownPhotos == [photos[1]])
        }

        @Test func clearingSearchShowsAllPhotos() async throws {
            let (viewModel, _, _) = try await makeLoadedSUT()
            viewModel.search(for: "nothing like this")
            #expect(viewModel.emptyMessage == "No photos match your search.")

            viewModel.search(for: "")

            #expect(viewModel.emptyMessage == nil)
            #expect(viewModel.numberOfPhotos == 3)
        }

        @Test func emptyAlbumIsExplainedOnlyAfterLoading() async throws {
            let (viewModel, interactor, _) = makeSUT()
            interactor.result = .success([])
            viewModel.search(for: "lake")
            #expect(viewModel.emptyMessage == nil)

            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .loaded }

            #expect(viewModel.emptyMessage == "This album has no photos.")
        }

        /// Photos stay on screen when a refresh fails, so a search must still update the grid.
        @Test func searchStillUpdatesAfterFailedRefresh() async throws {
            let (viewModel, interactor, _) = try await makeLoadedSUT()
            interactor.result = .failure(TestError())
            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .failed(ErrorMessage(TestError())) }

            var changes = 0
            let cancellable = viewModel.photosDidChangePublisher.sink { changes += 1 }
            viewModel.search(for: "lake")
            cancellable.cancel()

            #expect(changes == 1)
            #expect(viewModel.numberOfPhotos == 1)
        }

        /// Closing the screen before the photos arrive must be safe and must not leak.
        @Test func closingScreenWhileLoadingReleasesViewModel() async throws {
            var viewModel: AlbumPhotosViewModel? = makeSUT().0
            weak var weakViewModel: AlbumPhotosViewModel?
            weakViewModel = viewModel
            viewModel?.load()
            viewModel = nil
            #expect(weakViewModel == nil)
        }

        private func makeSUT() -> SUT {
            let interactor = AlbumPhotosInteractorMock()
            interactor.result = .success(photos)
            let wireFrame = AlbumPhotosWireFrameMock()
            let viewModel = AlbumPhotosViewModel(album: Album(id: 1, title: "Album"),
                                                 interactor: interactor,
                                                 wireFrame: wireFrame)
            return (viewModel, interactor, wireFrame)
        }

        private func makeLoadedSUT() async throws -> SUT {
            let sut = makeSUT()
            sut.0.load()
            try await waitUntil { sut.0.statePublisher.latest == .loaded }
            return sut
        }
    }
}
