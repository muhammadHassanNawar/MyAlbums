//
//  PhotoViewerModule.swift
//  MyAlbums
//

import UIKit

/// Builds the photo viewer and connects its layers.
@MainActor
enum PhotoViewerModule {
    static func build(items: any MediaList,
                      startIndex: Int,
                      albumID: String,
                      library: any AlbumLibrary) -> UIViewController {
        let wireFrame = PhotoViewerWireFrame()
        let viewModel = PhotoViewerViewModel(items: items,
                                             startIndex: startIndex,
                                             albumID: albumID,
                                             interactor: PhotoViewerInteractor(library: library),
                                             wireFrame: wireFrame)
        let viewController = PhotoViewerViewController(viewModel: viewModel)
        wireFrame.viewController = viewController
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.modalPresentationStyle = .fullScreen
        return navigationController
    }
}
