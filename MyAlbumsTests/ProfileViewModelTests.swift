//
//  ProfileViewModelTests.swift
//  MyAlbumsTests
//

import Testing
import Foundation
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct ProfileViewModelTests {
        private let albums = [Album(id: 1, title: "First"), Album(id: 2, title: "Second")]

        @Test func loadShowsUserAndAlbums() async throws {
            let (viewModel, interactor, _) = makeSUT()
            interactor.albumsResult = .success(albums)

            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .loaded }

            #expect(viewModel.userInfo?.name == "Leanne Graham")
            #expect(viewModel.userInfo?.address == "Kulas Light, Apt. 556, Gwenborough, 92998-3874")
            #expect(viewModel.numberOfAlbums == 2)
            #expect(viewModel.albumTitle(at: 1) == "Second")
        }

        @Test func failedLoadCanBeRetried() async throws {
            let (viewModel, interactor, _) = makeSUT()
            interactor.albumsResult = .failure(TestError())
            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .failed(ErrorMessage(TestError())) }
            #expect(viewModel.numberOfAlbums == 0)

            interactor.albumsResult = .success(albums)
            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .loaded }
            #expect(viewModel.numberOfAlbums == 2)
        }

        @Test func selectingAlbumOpensIt() async throws {
            let (viewModel, interactor, wireFrame) = makeSUT()
            interactor.albumsResult = .success(albums)
            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .loaded }

            viewModel.didSelectAlbum(at: 1)
            viewModel.didSelectAlbum(at: 5)

            #expect(wireFrame.shownAlbums == [albums[1]])
        }

        private func makeSUT() -> (ProfileViewModel, ProfileInteractorMock, ProfileWireFrameMock) {
            let interactor = ProfileInteractorMock()
            let wireFrame = ProfileWireFrameMock()
            return (ProfileViewModel(userID: 1, interactor: interactor, wireFrame: wireFrame), interactor, wireFrame)
        }
    }
}
