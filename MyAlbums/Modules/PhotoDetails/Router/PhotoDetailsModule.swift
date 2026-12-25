//
//  PhotoDetailsModule.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

/// Builds the photo details screen and connects its layers.
@MainActor
enum PhotoDetailsModule {
    static func build(photo: Photo) -> UIViewController {
        let wireFrame = PhotoDetailsWireFrame()
        let viewModel = PhotoDetailsViewModel(photo: photo, wireFrame: wireFrame)
        let viewController = PhotoDetailsViewController(viewModel: viewModel)
        wireFrame.viewController = viewController
        return viewController
    }
}
