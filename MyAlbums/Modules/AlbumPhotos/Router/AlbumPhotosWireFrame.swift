//
//  AlbumPhotosWireFrame.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

@MainActor
protocol AlbumPhotosWireFrameProtocol {
    func showDetails(of photo: Photo)
}

@MainActor
final class AlbumPhotosWireFrame: AlbumPhotosWireFrameProtocol {
    weak var viewController: UIViewController?

    func showDetails(of photo: Photo) {
        viewController?.present(PhotoDetailsModule.build(photo: photo), animated: true)
    }
}
