//
//  ErrorMessage.swift
//  MyAlbums
//

import Foundation

/// What the user sees about an error: what happened, why, and what to do next.
struct ErrorMessage: Equatable, Sendable {
    let title: String
    let explanation: String
    let suggestion: String

    init(title: String, explanation: String, suggestion: String) {
        self.title = title
        self.explanation = explanation
        self.suggestion = suggestion
    }

    init(_ error: Error) {
        let fallback = NetworkError.unexpected
        let described = error as? LocalizedError
        title = described?.errorDescription ?? fallback.errorDescription ?? ""
        explanation = described?.failureReason ?? fallback.failureReason ?? ""
        suggestion = described?.recoverySuggestion ?? fallback.recoverySuggestion ?? ""
    }
}
