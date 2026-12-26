//
//  AlbumPhotosModule.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

/// Builds the album photos screen and connects its layers.
@MainActor
enum AlbumPhotosModule {
    static func build(album: Album, services: AppServices) -> UIViewController {
        let wireFrame = AlbumPhotosWireFrame()
        let viewModel = AlbumPhotosViewModel(album: album,
                                             interactor: AlbumPhotosInteractor(networkService: services.networkService),
                                             wireFrame: wireFrame)
        let viewController = AlbumPhotosViewController(viewModel: viewModel)
        wireFrame.viewController = viewController
        return viewController
    }
}
