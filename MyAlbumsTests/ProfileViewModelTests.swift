//
//  ProfileViewModelTests.swift
//  MyAlbumsTests
//

import XCTest
@testable import MyAlbums

@MainActor
final class ProfileViewModelTests: XCTestCase {
    private let albums = [Album(id: 1, title: "First"), Album(id: 2, title: "Second")]

    func testLoadShowsUserAndAlbums() async {
        let (viewModel, interactor, _) = makeSUT()
        interactor.albumsResult = .success(albums)

        await wait(for: .loaded, from: viewModel.statePublisher) { viewModel.load() }

        XCTAssertEqual(viewModel.userInfo?.name, "Leanne Graham")
        XCTAssertEqual(viewModel.userInfo?.address, "Kulas Light, Apt. 556, Gwenborough, 92998-3874")
        XCTAssertEqual(viewModel.numberOfAlbums, 2)
        XCTAssertEqual(viewModel.albumTitle(at: 1), "Second")
    }

    func testFailedLoadCanBeRetried() async {
        let (viewModel, interactor, _) = makeSUT()
        interactor.albumsResult = .failure(TestError())
        await wait(for: .failed(message: "Test error"), from: viewModel.statePublisher) { viewModel.load() }
        XCTAssertEqual(viewModel.numberOfAlbums, 0)

        interactor.albumsResult = .success(albums)
        await wait(for: .loaded, from: viewModel.statePublisher) { viewModel.load() }
        XCTAssertEqual(viewModel.numberOfAlbums, 2)
    }

    func testSelectingAlbumOpensIt() async {
        let (viewModel, interactor, wireFrame) = makeSUT()
        interactor.albumsResult = .success(albums)
        await wait(for: .loaded, from: viewModel.statePublisher) { viewModel.load() }

        viewModel.didSelectAlbum(at: 1)
        viewModel.didSelectAlbum(at: 5)

        XCTAssertEqual(wireFrame.shownAlbums, [albums[1]])
    }

    private func makeSUT() -> (ProfileViewModel, ProfileInteractorMock, ProfileWireFrameMock) {
        let interactor = ProfileInteractorMock()
        let wireFrame = ProfileWireFrameMock()
        return (ProfileViewModel(userID: 1, interactor: interactor, wireFrame: wireFrame), interactor, wireFrame)
    }
}
