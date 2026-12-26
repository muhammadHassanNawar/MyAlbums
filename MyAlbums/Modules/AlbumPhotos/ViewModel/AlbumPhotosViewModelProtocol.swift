//
//  AlbumPhotosViewModelProtocol.swift
//  MyAlbums
//

import Combine
import Foundation

/// How the grid has to follow a change.
enum GridUpdate {
    case reload
    /// Only some cells change. The grid must call `apply` inside its batch update, because the
    /// number of items may only change there.
    case batch(MediaListChange, apply: () -> Void)
}

@MainActor
protocol AlbumPhotosViewModelProtocol: AnyObject {
    var title: String { get }
    var statePublisher: AnyPublisher<ViewState, Never> { get }
    var updatePublisher: AnyPublisher<GridUpdate, Never> { get }
    var mediaLoader: any MediaLoading { get }
    var supportsSearch: Bool { get }
    var numberOfItems: Int { get }
    /// True when the album has items, even if the search hides them.
    var hasItems: Bool { get }
    /// Explains why there is nothing to show. Nil while loading and when there are items.
    var emptyMessage: String? { get }

    func load()
    func item(at index: Int) -> MediaItem
    func search(for text: String)
    func didSelectItem(at index: Int)
}
