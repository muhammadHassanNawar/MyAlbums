//
//  AlbumPhotosModule.swift
//  MyAlbums
//

import UIKit

/// Builds the album photos screen and connects its layers.
@MainActor
enum AlbumPhotosModule {
    static func build(album: Album, library: any AlbumLibrary) -> UIViewController {
        let wireFrame = AlbumPhotosWireFrame(library: library)
        let viewModel = AlbumPhotosViewModel(album: album,
                                             interactor: AlbumPhotosInteractor(library: library),
                                             wireFrame: wireFrame)
        let viewController = AlbumPhotosViewController(viewModel: viewModel)
        wireFrame.viewController = viewController
        return viewController
    }
}
