//
//  LibrarySettings.swift
//  MyAlbums
//

import Foundation

/// Where the albums on screen come from.
enum LibrarySource: String, Sendable {
    case photos
    case demo
}

/// Remembers which albums the user chose to see.
@MainActor
final class LibrarySettings {
    private static let sourceKey = "librarySource"
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    /// Nil until the user has chosen for the first time.
    var source: LibrarySource? {
        get { defaults.string(forKey: Self.sourceKey).flatMap(LibrarySource.init) }
        set { defaults.set(newValue?.rawValue, forKey: Self.sourceKey) }
    }
}
