//
//  NetworkError.swift
//  MyAlbums
//

import Foundation

/// Errors in a form that can be shown to the user.
enum NetworkError: LocalizedError, Equatable {
    case connection
    case server(statusCode: Int)
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .connection:
            return String(localized: "Could not reach the server. Check your internet connection and try again.")
        case .server(let statusCode):
            return String(localized: "The server returned an error (\(statusCode)). Please try again later.")
        case .invalidResponse:
            return String(localized: "The server returned data the app could not read.")
        }
    }
}
