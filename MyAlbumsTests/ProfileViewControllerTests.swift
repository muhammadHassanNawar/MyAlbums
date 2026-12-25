//
//  ProfileViewControllerTests.swift
//  MyAlbumsTests
//

import XCTest
@testable import MyAlbums

@MainActor
final class ProfileViewControllerTests: XCTestCase {
    private var window: UIWindow?

    override func tearDown() async throws {
        window?.isHidden = true
        window = nil
    }

    func testFailedLoadShowsAlertWithRetry() async throws {
        let interactor = ProfileInteractorMock()
        interactor.userResult = .failure(NetworkError.connection)
        let viewModel = ProfileViewModel(userID: 1, interactor: interactor, wireFrame: ProfileWireFrameMock())
        let viewController = ProfileViewController(viewModel: viewModel)
        try show(viewController)

        let alertAppears = expectation(for: NSPredicate { _, _ in
            viewController.presentedViewController is UIAlertController
        }, evaluatedWith: nil)
        await fulfillment(of: [alertAppears], timeout: 5)

        let alert = try XCTUnwrap(viewController.presentedViewController as? UIAlertController)
        XCTAssertEqual(alert.title, "Something went wrong")
        XCTAssertEqual(alert.message, NetworkError.connection.localizedDescription)
        XCTAssertEqual(alert.actions.map(\.title), ["Cancel", "Retry"])
    }

    private func show(_ viewController: UIViewController) throws {
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = viewController
        window.makeKeyAndVisible()
        self.window = window
    }
}
