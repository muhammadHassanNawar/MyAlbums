//
//  Album.swift
//  MyAlbums
//

import Foundation

/// An album of the photo library or of the demo.
struct Album: Identifiable, Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case user
        /// Filled by the system, such as Favorites or Videos.
        case smart
    }

    let id: String
    var title: String
    let kind: Kind
    var itemCount: Int
    /// The item whose image represents the album. Nil when the album is empty.
    var cover: MediaItem?
    let capabilities: AlbumCapabilities
}

/// The changes an album allows. Albums made by the system allow few or none.
struct AlbumCapabilities: OptionSet, Sendable {
    let rawValue: Int

    static let rename = AlbumCapabilities(rawValue: 1 << 0)
    static let delete = AlbumCapabilities(rawValue: 1 << 1)
    static let addItems = AlbumCapabilities(rawValue: 1 << 2)
    static let removeItems = AlbumCapabilities(rawValue: 1 << 3)
    static let reorder = AlbumCapabilities(rawValue: 1 << 4)
    static let all: AlbumCapabilities = [.rename, .delete, .addItems, .removeItems, .reorder]
}
