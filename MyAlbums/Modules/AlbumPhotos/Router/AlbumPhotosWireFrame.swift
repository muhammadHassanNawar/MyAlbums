//
//  AlbumPhotosWireFrame.swift
//  MyAlbums
//

import UIKit

@MainActor
protocol AlbumPhotosWireFrameProtocol: AnyObject {
    func showViewer(for items: any MediaList, startingAt index: Int, albumID: String)
}

@MainActor
final class AlbumPhotosWireFrame: AlbumPhotosWireFrameProtocol {
    weak var viewController: UIViewController?

    private let library: any AlbumLibrary

    init(library: any AlbumLibrary) {
        self.library = library
    }

    func showViewer(for items: any MediaList, startingAt index: Int, albumID: String) {
        let viewer = PhotoViewerModule.build(items: items, startIndex: index, albumID: albumID, library: library)
        viewController?.present(viewer, animated: true)
    }
}
