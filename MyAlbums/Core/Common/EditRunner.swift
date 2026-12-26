//
//  EditRunner.swift
//  MyAlbums
//

import Combine
import Foundation

/// Runs the user's changes, and reports what can be undone and what went wrong.
@MainActor
final class EditRunner {
    let undoSubject = PassthroughSubject<UndoableChange, Never>()
    let errorSubject = PassthroughSubject<ErrorMessage, Never>()

    /// The change is not cancelled when the screen closes, because the user already asked for it.
    func run(_ edit: @escaping @MainActor () async throws -> UndoableChange?) {
        Task {
            do {
                if let change = try await edit() { undoSubject.send(change) }
            } catch is CancellationError {
                // The user answered "Don't Allow" to the system's question.
            } catch {
                Diagnostics.log(error, while: "changing the library")
                errorSubject.send(ErrorMessage(error))
            }
        }
    }

    func undo(_ change: UndoableChange) {
        run {
            try await change.undo()
            return nil
        }
    }
}
