//
//  MediaItem.swift
//  MyAlbums
//

import Foundation

/// A photo, Live Photo or video.
struct MediaItem: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        case photo
        case livePhoto
        case video(duration: TimeInterval)
    }

    let id: String
    let kind: Kind
    var creationDate: Date?
    /// Only demo photos have titles.
    var title: String?
    /// Where a demo photo is downloaded from. Always nil for the user's own photos.
    var remoteURL: URL?
}
