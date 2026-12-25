//
//  ViewStateWaiting.swift
//  MyAlbumsTests
//

import Combine
import XCTest
@testable import MyAlbums

extension XCTestCase {
    /// Runs `action`, then waits until the publisher reports `state`.
    @MainActor
    func wait(for state: ViewState,
              from publisher: AnyPublisher<ViewState, Never>,
              after action: () -> Void) async {
        let reached = expectation(description: "Reaches \(state)")
        reached.assertForOverFulfill = false
        let cancellable = publisher
            .dropFirst()
            .filter { $0 == state }
            .sink { _ in reached.fulfill() }
        action()
        await fulfillment(of: [reached], timeout: 2)
        cancellable.cancel()
    }
}
