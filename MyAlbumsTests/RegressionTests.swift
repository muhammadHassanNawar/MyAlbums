//
//  RegressionTests.swift
//  MyAlbumsTests
//

import Foundation
import Testing
import UIKit
@testable import MyAlbums

extension UnitTests {
    /// Bugs that were fixed once and must not come back.
    @MainActor
    struct RegressionTests {
        /// Cancelling the task that waits for a response must also stop the download.
        @Test func cancellingTaskStopsRequest() async throws {
            HangingURLProtocol.reset()
            let configuration = URLSessionConfiguration.ephemeral
            configuration.protocolClasses = [HangingURLProtocol.self]
            let service = URLSessionNetworkService(configuration: configuration)

            let task = Task<[AlbumResponse], Error> { try await service.request(.albums(userID: 1)) }
            try await waitUntil { HangingURLProtocol.isStarted }
            task.cancel()

            try await waitUntil { HangingURLProtocol.isStopped }
            await #expect(throws: CancellationError.self) { try await task.value }
        }

        /// An error that arrives while another screen covers this one must still be visible afterwards.
        @Test func errorIsNotLostWhileAnotherScreenIsPresented() async throws {
            let provider = DemoContentProviderMock()
            provider.result = .failure(NetworkError.offline)
            let library = DemoAlbumLibrary.fixture(provider: provider)
            let viewController = AlbumsModule.build(library: library, source: .demo, switcher: nil)
            let window = try TestWindow(showing: viewController)
            defer { window.close() }

            viewController.present(UIViewController(), animated: false)
            try await waitUntil { viewController.view.find(StateView.self) != nil }
            viewController.dismiss(animated: false)
            try await waitUntil { viewController.presentedViewController == nil }

            #expect(viewController.view.find(StateView.self) != nil, "The error was lost")
        }
    }
}

/// Never answers, and reports when the system starts and stops the request.
final class HangingURLProtocol: URLProtocol {
    nonisolated(unsafe) static var isStarted = false
    nonisolated(unsafe) static var isStopped = false

    static func reset() {
        isStarted = false
        isStopped = false
    }

    override static func canInit(with request: URLRequest) -> Bool { true }
    override static func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() { Self.isStarted = true }
    override func stopLoading() { Self.isStopped = true }
}
