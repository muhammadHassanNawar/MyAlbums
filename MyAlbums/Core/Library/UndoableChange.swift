//
//  UndoableChange.swift
//  MyAlbums
//

import Foundation

/// A change that was just made, and how to take it back.
struct UndoableChange {
    /// What happened, for example "3 items removed from Holiday".
    let message: String
    let undo: @MainActor () async throws -> Void
}
