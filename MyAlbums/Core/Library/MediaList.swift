//
//  MediaList.swift
//  MyAlbums
//

import Foundation

/// The items of an album, in order.
///
/// Items are read one at a time, so a list of 10,000 photos does not have to be in memory.
protocol MediaList: Sendable {
    var count: Int { get }
    func item(at index: Int) -> MediaItem
    func index(ofItemWithID id: String) -> Int?
}

extension MediaList {
    var isEmpty: Bool { count == 0 }
}

/// A list that is already in memory. Used for the demo and for search results.
struct ArrayMediaList: MediaList, Equatable {
    var items: [MediaItem]

    init(_ items: [MediaItem] = []) {
        self.items = items
    }

    var count: Int { items.count }
    func item(at index: Int) -> MediaItem { items[index] }
    func index(ofItemWithID id: String) -> Int? { items.firstIndex { $0.id == id } }
}
