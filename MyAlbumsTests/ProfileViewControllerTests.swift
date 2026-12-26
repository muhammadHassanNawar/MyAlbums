//
//  ProfileViewControllerTests.swift
//  MyAlbumsTests
//

import Testing
import UIKit
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct ProfileViewControllerTests {
        @Test func failedLoadShowsInlineErrorThatCanBeRetried() async throws {
            let interactor = ProfileInteractorMock()
            interactor.userResult = .failure(NetworkError.offline)
            interactor.albumsResult = .success([Album(id: 1, title: "First")])
            let viewModel = ProfileViewModel(userID: 1, interactor: interactor, wireFrame: ProfileWireFrameMock())
            let viewController = ProfileViewController(viewModel: viewModel)
            let window = try TestWindow(showing: viewController)
            defer { window.close() }
            try await waitUntil { viewController.view.find(StateView.self) != nil }

            let texts = viewController.view.findAll(UILabel.self).compactMap(\.text)
            #expect(texts.contains("No internet connection"))
            interactor.userResult = .success(.fixture())
            let buttons = viewController.view.findAll(UIButton.self)
            let retry = try #require(buttons.first { $0.configuration?.title == "Try Again" })
            retry.sendActions(for: .primaryActionTriggered)
            try await waitUntil { viewModel.numberOfAlbums == 1 }
            #expect(viewController.view.find(StateView.self) == nil)
        }

        @Test func failedRefreshKeepsContentAndShowsBanner() async throws {
            let interactor = ProfileInteractorMock()
            interactor.albumsResult = .success([Album(id: 1, title: "First")])
            let viewModel = ProfileViewModel(userID: 1, interactor: interactor, wireFrame: ProfileWireFrameMock())
            let viewController = ProfileViewController(viewModel: viewModel)
            let window = try TestWindow(showing: viewController)
            defer { window.close() }
            try await waitUntil { viewModel.numberOfAlbums == 1 }

            interactor.albumsResult = .failure(NetworkError.timeout)
            viewModel.load()
            try await waitUntil { viewController.view.find(BannerView.self) != nil }

            #expect(viewController.view.find(StateView.self) == nil)
            #expect(viewModel.numberOfAlbums == 1)
        }
    }
}
