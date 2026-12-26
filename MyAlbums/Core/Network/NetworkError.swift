//
//  NetworkError.swift
//  MyAlbums
//

import Foundation

/// Network failures, each with its own explanation and next step for the user.
enum NetworkError: Error, Equatable {
    case offline
    case timeout
    case unreachable
    case insecureConnection
    case server(statusCode: Int)
    case invalidResponse
    case unexpected

    /// Translates a URLSession error. A cancellation stays a `CancellationError`: it is not a failure.
    static func map(_ error: Error) -> Error {
        if error is CancellationError { return error }
        guard let code = (error as? URLError)?.code else { return NetworkError.unexpected }
        switch code {
        case .cancelled:
            return CancellationError()
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed, .internationalRoamingOff:
            return NetworkError.offline
        case .timedOut:
            return NetworkError.timeout
        case .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            return NetworkError.unreachable
        case .secureConnectionFailed, .serverCertificateHasBadDate, .serverCertificateUntrusted,
             .serverCertificateHasUnknownRoot, .serverCertificateNotYetValid, .clientCertificateRejected,
             .clientCertificateRequired, .appTransportSecurityRequiresSecureConnection:
            return NetworkError.insecureConnection
        default:
            return NetworkError.unexpected
        }
    }
}

// MARK: - LocalizedError
extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .offline: return String(localized: "No internet connection")
        case .timeout: return String(localized: "The request took too long")
        case .unreachable: return String(localized: "The server cannot be reached")
        case .insecureConnection: return String(localized: "No secure connection")
        case .server, .invalidResponse: return String(localized: "The server has a problem")
        case .unexpected: return String(localized: "Something went wrong")
        }
    }

    var failureReason: String? {
        switch self {
        case .offline:
            return String(localized: "Your device is not connected to the internet.")
        case .timeout:
            return String(localized: "The server did not answer in time.")
        case .unreachable:
            return String(localized: "The server's address could not be found or did not respond.")
        case .insecureConnection:
            return String(localized: "A private connection to the server could not be made.")
        case .server(let statusCode):
            return String(localized: "The server answered with error \(statusCode).")
        case .invalidResponse:
            return String(localized: "The server sent data that the app cannot read.")
        case .unexpected:
            return String(localized: "An unexpected error happened.")
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .offline:
            return String(localized: "Check Wi-Fi or mobile data, then try again.")
        case .insecureConnection:
            return String(localized: "Try another network. Some networks interfere with secure connections.")
        case .timeout, .unreachable, .server, .invalidResponse, .unexpected:
            return String(localized: "Wait a moment, then try again.")
        }
    }
}
