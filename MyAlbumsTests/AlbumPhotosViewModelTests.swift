//
//  AlbumPhotosViewModelTests.swift
//  MyAlbumsTests
//

import XCTest
@testable import MyAlbums

@MainActor
final class AlbumPhotosViewModelTests: XCTestCase {
    private let photos = [Photo.fixture(title: "Red Sunset"),
                          Photo.fixture(title: "Blue lake"),
                          Photo.fixture(title: "sunset at sea")]

    func testSearchIgnoresCaseAndSurroundingSpaces() async {
        let (viewModel, _, _) = await makeLoadedSUT()

        viewModel.search(for: "  SUNSET ")

        XCTAssertEqual(viewModel.numberOfPhotos, 2)
        XCTAssertEqual(viewModel.photo(at: 1), photos[2])
    }

    /// The index refers to the search results, not to the full list of photos.
    func testSelectingSearchResultOpensThatPhoto() async {
        let (viewModel, _, wireFrame) = await makeLoadedSUT()
        viewModel.search(for: "lake")

        viewModel.didSelectPhoto(at: 0)

        XCTAssertEqual(wireFrame.shownPhotos, [photos[1]])
    }

    func testClearingSearchShowsAllPhotos() async {
        let (viewModel, _, _) = await makeLoadedSUT()
        viewModel.search(for: "nothing like this")
        XCTAssertEqual(viewModel.emptyMessage, "No photos match your search.")

        viewModel.search(for: "")

        XCTAssertNil(viewModel.emptyMessage)
        XCTAssertEqual(viewModel.numberOfPhotos, 3)
    }

    func testEmptyAlbumIsExplainedOnlyAfterLoading() async {
        let (viewModel, interactor, _) = makeSUT()
        interactor.result = .success([])
        viewModel.search(for: "lake")
        XCTAssertNil(viewModel.emptyMessage)

        await wait(for: .loaded, from: viewModel.statePublisher) { viewModel.load() }

        XCTAssertEqual(viewModel.emptyMessage, "This album has no photos.")
    }

    /// Photos stay on screen when a refresh fails, so a search must still update the grid.
    func testSearchStillUpdatesAfterFailedRefresh() async {
        let (viewModel, interactor, _) = await makeLoadedSUT()
        interactor.result = .failure(TestError())
        await wait(for: .failed(message: "Test error"), from: viewModel.statePublisher) { viewModel.load() }

        var changes = 0
        let cancellable = viewModel.photosDidChangePublisher.sink { changes += 1 }
        viewModel.search(for: "lake")
        cancellable.cancel()

        XCTAssertEqual(changes, 1)
        XCTAssertEqual(viewModel.numberOfPhotos, 1)
    }

    /// Closing the screen before the photos arrive must be safe and must not leak.
    func testClosingScreenWhileLoadingReleasesViewModel() async {
        var viewModel: AlbumPhotosViewModel? = makeSUT().0
        weak var weakViewModel: AlbumPhotosViewModel?
        weakViewModel = viewModel
        viewModel?.load()
        viewModel = nil
        XCTAssertNil(weakViewModel)
    }

    private func makeSUT() -> (AlbumPhotosViewModel, AlbumPhotosInteractorMock, AlbumPhotosWireFrameMock) {
        let interactor = AlbumPhotosInteractorMock()
        interactor.result = .success(photos)
        let wireFrame = AlbumPhotosWireFrameMock()
        let viewModel = AlbumPhotosViewModel(album: Album(id: 1, title: "Album"),
                                             interactor: interactor,
                                             wireFrame: wireFrame)
        return (viewModel, interactor, wireFrame)
    }

    private func makeLoadedSUT() async -> (AlbumPhotosViewModel, AlbumPhotosInteractorMock, AlbumPhotosWireFrameMock) {
        let sut = makeSUT()
        await wait(for: .loaded, from: sut.0.statePublisher) { sut.0.load() }
        return sut
    }
}
