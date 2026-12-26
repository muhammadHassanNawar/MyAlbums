//
//  AlbumsViewModelProtocol.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
protocol AlbumsViewModelProtocol: AnyObject {
    var title: String { get }
    var source: LibrarySource { get }
    var statePublisher: AnyPublisher<ViewState, Never> { get }
    /// Fires after the visible albums change, because of a load or a search.
    var albumsDidChangePublisher: AnyPublisher<Void, Never> { get }
    /// Fires after a change that can be undone.
    var undoPublisher: AnyPublisher<UndoableChange, Never> { get }
    /// Fires when a change could not be made.
    var editErrorPublisher: AnyPublisher<ErrorMessage, Never> { get }
    var mediaLoader: any MediaLoading { get }
    var access: LibraryAccess { get }
    var owner: UserInfo? { get }
    var numberOfAlbums: Int { get }
    /// True when there are albums, even if the search hides them.
    var hasAlbums: Bool { get }
    /// Explains why there are no albums to show. Nil while loading and when there are albums.
    var emptyMessage: String? { get }
    /// Tells the user that an offline copy is on screen.
    var offlineNotice: String? { get }

    func load(isRefresh: Bool)
    /// Loads again if the user changed the app's access in Settings.
    func checkAccess()
    func album(at index: Int) -> Album
    func search(for text: String)
    func didSelectAlbum(at index: Int)

    func createAlbum(title: String)
    func rename(_ album: Album, to title: String)
    func delete(_ album: Album)
    func add(_ items: [MediaItem], to album: Album)
    func undo(_ change: UndoableChange)

    func choosePhotosToShare()
    func openSettings()
    func use(_ source: LibrarySource)
    func showPrivacy()
}
