//
//  ProfileWireFrame.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

@MainActor
protocol ProfileWireFrameProtocol {
    func showPhotos(of album: Album)
}

@MainActor
final class ProfileWireFrame: ProfileWireFrameProtocol {
    weak var viewController: UIViewController?

    func showPhotos(of album: Album) {
        let photosViewController = AlbumPhotosModule.build(album: album)
        viewController?.navigationController?.pushViewController(photosViewController, animated: true)
    }
}
