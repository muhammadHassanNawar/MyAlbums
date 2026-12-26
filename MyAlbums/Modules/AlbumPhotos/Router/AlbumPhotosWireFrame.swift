//
//  AlbumPhotosWireFrame.swift
//  MyAlbums
//

import UIKit

@MainActor
protocol AlbumPhotosWireFrameProtocol: AnyObject {
    func showViewer(for items: any MediaList, startingAt index: Int, albumID: String)
    func showPicker(for album: Album, onPick: @escaping ([MediaItem]) -> Void)
    /// Ends choosing photos. Nil when the user cancelled.
    func finishPicking(_ items: [MediaItem]?)
}

@MainActor
final class AlbumPhotosWireFrame: AlbumPhotosWireFrameProtocol {
    weak var viewController: UIViewController?

    private let library: any AlbumLibrary
    private let onPick: (([MediaItem]) -> Void)?

    init(library: any AlbumLibrary, onPick: (([MediaItem]) -> Void)?) {
        self.library = library
        self.onPick = onPick
    }

    func showViewer(for items: any MediaList, startingAt index: Int, albumID: String) {
        let viewer = PhotoViewerModule.build(items: items, startIndex: index, albumID: albumID, library: library)
        viewController?.present(viewer, animated: true)
    }

    func showPicker(for album: Album, onPick: @escaping ([MediaItem]) -> Void) {
        let picker = AlbumPhotosModule.buildPicker(for: album, library: library, onPick: onPick)
        viewController?.present(picker, animated: true)
    }

    func finishPicking(_ items: [MediaItem]?) {
        if let items = items { onPick?(items) }
        viewController?.dismiss(animated: true)
    }
}
