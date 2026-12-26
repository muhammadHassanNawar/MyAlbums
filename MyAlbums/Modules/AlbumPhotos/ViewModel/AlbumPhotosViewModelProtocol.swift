//
//  AlbumPhotosViewModelProtocol.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Combine

@MainActor
protocol AlbumPhotosViewModelProtocol: AnyObject {
    var title: String { get }
    var statePublisher: AnyPublisher<ViewState, Never> { get }
    /// Fires after the visible photos change, because of a load or a search.
    var photosDidChangePublisher: AnyPublisher<Void, Never> { get }
    var numberOfPhotos: Int { get }
    /// True when the album has photos, even if the search hides them.
    var hasPhotos: Bool { get }
    /// Explains why there are no photos to show. Nil while loading and when there are photos.
    var emptyMessage: String? { get }

    func load()
    func photo(at index: Int) -> Photo
    func search(for text: String)
    func didSelectPhoto(at index: Int)
}
