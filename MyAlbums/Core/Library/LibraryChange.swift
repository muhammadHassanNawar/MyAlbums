//
//  LibraryChange.swift
//  MyAlbums
//

import Foundation

/// Something changed in the library, possibly outside the app.
@MainActor
protocol LibraryChange {
    /// What the change means for a list that is on screen. Nil when the list is not affected.
    func change(for list: any MediaList, inAlbumWithID albumID: String) -> MediaListChange?
    /// The album's current title. Nil when it no longer exists.
    func title(ofAlbumWithID albumID: String) -> String?
}

/// How one list of items changed.
struct MediaListChange {
    let list: any MediaList
    /// Indexes in the old list.
    var removed = IndexSet()
    /// Indexes in the new list.
    var inserted = IndexSet()
    /// Indexes in the new list, for items whose content changed.
    var updated = IndexSet()
    /// False when the list has to be reloaded as a whole.
    var isIncremental = true
    var isAlbumDeleted = false
}
