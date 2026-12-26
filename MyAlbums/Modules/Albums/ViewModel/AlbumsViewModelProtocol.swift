//
//  AlbumsViewModelProtocol.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
protocol AlbumsViewModelProtocol: AnyObject {
    var title: String { get }
    var statePublisher: AnyPublisher<ViewState, Never> { get }
    /// Fires after the visible albums change, because of a load or a search.
    var albumsDidChangePublisher: AnyPublisher<Void, Never> { get }
    var mediaLoader: any MediaLoading { get }
    var owner: UserInfo? { get }
    var numberOfAlbums: Int { get }
    /// True when there are albums, even if the search hides them.
    var hasAlbums: Bool { get }
    /// Explains why there are no albums to show. Nil while loading and when there are albums.
    var emptyMessage: String? { get }
    /// Tells the user that an offline copy is on screen.
    var offlineNotice: String? { get }

    func load(isRefresh: Bool)
    func album(at index: Int) -> Album
    func search(for text: String)
    func didSelectAlbum(at index: Int)
}
