//
//  PhotoDetailsViewModel.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation

@MainActor
protocol PhotoDetailsViewModelProtocol: AnyObject {
    var photoTitle: String { get }
    var photoURL: URL { get }

    func didTapShare()
    func didTapClose()
}

@MainActor
final class PhotoDetailsViewModel: PhotoDetailsViewModelProtocol {
    var photoTitle: String { photo.title }
    var photoURL: URL { photo.url }

    private let photo: Photo
    private let wireFrame: PhotoDetailsWireFrameProtocol

    init(photo: Photo, wireFrame: PhotoDetailsWireFrameProtocol) {
        self.photo = photo
        self.wireFrame = wireFrame
    }

    func didTapShare() {
        wireFrame.showShareSheet(for: photo.url)
    }

    func didTapClose() {
        wireFrame.dismiss()
    }
}
