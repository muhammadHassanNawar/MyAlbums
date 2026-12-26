//
//  LibraryError.swift
//  MyAlbums
//

import Foundation

/// Problems with the library, in words that tell the user what to do.
enum LibraryError: Error, Equatable {
    case accessDenied
    case albumNotFound
    case itemNotFound
    case changeNotAllowed
    case emptyTitle
    case alreadyInAlbum
    case notEnoughStorage
    case cloudUnavailable
    case photoUnavailable
    case changeFailed
}

extension LibraryError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .accessDenied: return String(localized: "No access to your photos")
        case .albumNotFound: return String(localized: "This album no longer exists")
        case .itemNotFound: return String(localized: "This photo no longer exists")
        case .changeNotAllowed: return String(localized: "This album cannot be changed")
        case .emptyTitle: return String(localized: "The album needs a name")
        case .alreadyInAlbum: return String(localized: "Nothing was added")
        case .notEnoughStorage: return String(localized: "Not enough storage")
        case .cloudUnavailable: return String(localized: "The original is in iCloud")
        case .photoUnavailable: return String(localized: "This photo could not be loaded")
        case .changeFailed: return String(localized: "The change was not saved")
        }
    }

    var failureReason: String? {
        switch self {
        case .accessDenied:
            return String(localized: "The app is not allowed to use your photo library.")
        case .albumNotFound, .itemNotFound:
            return String(localized: "It may have been deleted in another app or on another device.")
        case .changeNotAllowed:
            return String(localized: "Albums made by the system are filled automatically.")
        case .emptyTitle:
            return String(localized: "The name cannot be empty.")
        case .alreadyInAlbum:
            return String(localized: "The album already has these photos.")
        case .notEnoughStorage:
            return String(localized: "Your device has no room left for this.")
        case .cloudUnavailable:
            return String(localized: "It is not on this device and could not be downloaded.")
        case .photoUnavailable, .changeFailed:
            return String(localized: "Your photo library reported a problem.")
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .accessDenied: return String(localized: "Allow access in Settings.")
        case .albumNotFound, .itemNotFound: return String(localized: "Go back and choose another one.")
        case .changeNotAllowed: return String(localized: "Choose one of your own albums.")
        case .emptyTitle: return String(localized: "Enter a name and save again.")
        case .alreadyInAlbum: return String(localized: "Choose other photos.")
        case .notEnoughStorage: return String(localized: "Free up some space, then try again.")
        case .cloudUnavailable: return String(localized: "Check your internet connection, then try again.")
        case .photoUnavailable, .changeFailed: return String(localized: "Wait a moment, then try again.")
        }
    }
}
