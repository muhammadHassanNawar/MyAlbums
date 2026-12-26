//
//  Waiting.swift
//  MyAlbumsTests
//

import Combine
import Foundation
import Testing
@testable import MyAlbums

/// Waits for a condition without a fixed delay.
@MainActor
func waitUntil(timeout: TimeInterval = 5,
               sourceLocation: SourceLocation = #_sourceLocation,
               _ condition: () -> Bool) async throws {
    let deadline = Date().addingTimeInterval(timeout)
    while !condition() {
        guard Date() < deadline else {
            Issue.record("The condition was not met in time", sourceLocation: sourceLocation)
            return
        }
        try await Task.sleep(nanoseconds: 20_000_000)
    }
}

extension Publisher where Output == ViewState, Failure == Never {
    /// The current state of a view model.
    var latest: ViewState? {
        var state: ViewState?
        sink { state = $0 }.cancel()
        return state
    }
}
