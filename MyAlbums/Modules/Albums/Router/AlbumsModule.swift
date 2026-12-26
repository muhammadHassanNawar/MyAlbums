//
//  AlbumsModule.swift
//  MyAlbums
//

import UIKit

/// Builds the albums screen and connects its layers.
@MainActor
enum AlbumsModule {
    static func build(library: any AlbumLibrary,
                      source: LibrarySource,
                      switcher: LibrarySwitching?) -> UIViewController {
        let wireFrame = AlbumsWireFrame(library: library, switcher: switcher)
        let viewModel = AlbumsViewModel(source: source,
                                        interactor: AlbumsInteractor(library: library),
                                        wireFrame: wireFrame)
        let viewController = AlbumsViewController(viewModel: viewModel)
        wireFrame.viewController = viewController
        return viewController
    }
}
