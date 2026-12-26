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
    var titlePublisher: AnyPublisher<String, Never> { get }
    var statePublisher: AnyPublisher<ViewState, Never> { get }
    var updatePublisher: AnyPublisher<GridUpdate, Never> { get }
    /// Fires after a change that can be undone.
    var undoPublisher: AnyPublisher<UndoableChange, Never> { get }
    /// Fires when a change could not be made.
    var editErrorPublisher: AnyPublisher<ErrorMessage, Never> { get }
    var mediaLoader: any MediaLoading { get }
    var supportsSearch: Bool { get }
    /// True when the grid is used to choose photos for an album.
    var isPicker: Bool { get }
    var capabilities: AlbumCapabilities { get }
    /// False while a search hides some of the items.
    var canReorder: Bool { get }
    var numberOfItems: Int { get }
    /// True when the album has items, even if the search hides them.
    var hasItems: Bool { get }
    /// Explains why there is nothing to show. Nil while loading and when there are items.
    var emptyMessage: String? { get }

    func load()
    func item(at index: Int) -> MediaItem
    func search(for text: String)
    func didSelectItem(at index: Int)

    func addPhotos()
    func removeItems(at indexes: [Int])
    func moveItem(at index: Int, to newIndex: Int)
    func undo(_ change: UndoableChange)
    /// Ends choosing photos. Nil when the user cancelled.
    func finishPicking(at indexes: [Int]?)
}
