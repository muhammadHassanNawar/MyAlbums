//
//  PhotoDetailsWireFrame.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

@MainActor
protocol PhotoDetailsWireFrameProtocol {
    func showShareSheet(for url: URL)
    func dismiss()
}

@MainActor
final class PhotoDetailsWireFrame: PhotoDetailsWireFrameProtocol {
    weak var viewController: UIViewController?

    func showShareSheet(for url: URL) {
        let shareSheet = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        viewController?.present(shareSheet, animated: true)
    }

    func dismiss() {
        viewController?.dismiss(animated: true)
    }
}
