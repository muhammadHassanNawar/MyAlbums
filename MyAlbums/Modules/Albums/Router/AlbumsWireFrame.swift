//
//  AlbumsWireFrame.swift
//  MyAlbums
//

import UIKit

@MainActor
protocol AlbumsWireFrameProtocol: AnyObject {
    func showPhotos(of album: Album)
}

@MainActor
final class AlbumsWireFrame: AlbumsWireFrameProtocol {
    weak var viewController: UIViewController?

    private let library: any AlbumLibrary

    init(library: any AlbumLibrary) {
        self.library = library
    }

    func showPhotos(of album: Album) {
        let photosViewController = AlbumPhotosModule.build(album: album, library: library)
        viewController?.navigationController?.pushViewController(photosViewController, animated: true)
    }
}
