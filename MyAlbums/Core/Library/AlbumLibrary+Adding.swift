//
//  AlbumLibrary+Adding.swift
//  MyAlbums
//

import Foundation

extension AlbumLibrary {
    /// Adds the items that are not in the album yet.
    func addNewItems(_ items: [MediaItem], to album: Album) async throws -> UndoableChange {
        let existing = try await loadItems(inAlbumWithID: album.id)
        // Undo must not remove items that were in the album before.
        let newIDs = items.map(\.id).filter { existing.index(ofItemWithID: $0) == nil }
        guard !newIDs.isEmpty else { throw LibraryError.alreadyInAlbum }
        try await addItems(withIDs: newIDs, toAlbumWithID: album.id, at: nil)
        return UndoableChange(message: String(localized: "\(newIDs.count) items added")) {
            try await self.removeItems(withIDs: newIDs, fromAlbumWithID: album.id)
        }
    }
}
