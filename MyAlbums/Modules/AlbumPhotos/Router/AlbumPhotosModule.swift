//
//  AlbumPhotosModule.swift
//  MyAlbums
//

import UIKit

/// Builds the grid of an album's photos and connects its layers.
@MainActor
enum AlbumPhotosModule {
    static func build(album: Album, library: any AlbumLibrary) -> UIViewController {
        build(content: .album(album), library: library, onPick: nil)
    }

    /// Builds a grid of the whole library, to choose what to add to an album.
    static func buildPicker(for album: Album,
                            library: any AlbumLibrary,
                            onPick: @escaping ([MediaItem]) -> Void) -> UIViewController {
        UINavigationController(rootViewController: build(content: .everything(addingTo: album),
                                                         library: library,
                                                         onPick: onPick))
    }

    private static func build(content: AlbumPhotosContent,
                              library: any AlbumLibrary,
                              onPick: (([MediaItem]) -> Void)?) -> UIViewController {
        let wireFrame = AlbumPhotosWireFrame(library: library, onPick: onPick)
        let viewModel = AlbumPhotosViewModel(content: content,
                                             interactor: AlbumPhotosInteractor(library: library),
                                             wireFrame: wireFrame)
        let viewController = AlbumPhotosViewController(viewModel: viewModel)
        wireFrame.viewController = viewController
        return viewController
    }
}
