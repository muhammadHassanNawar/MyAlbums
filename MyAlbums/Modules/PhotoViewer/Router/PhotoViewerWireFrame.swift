//
//  PhotoViewerWireFrame.swift
//  MyAlbums
//

import UIKit

@MainActor
protocol PhotoViewerWireFrameProtocol: AnyObject {
    func showShareSheet(for fileURL: URL)
    func close()
}

@MainActor
final class PhotoViewerWireFrame: PhotoViewerWireFrameProtocol {
    weak var viewController: UIViewController?

    func showShareSheet(for fileURL: URL) {
        let shareSheet = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
        // The iPad shows the sheet as a popover that points at the button.
        shareSheet.popoverPresentationController?.barButtonItem = viewController?.navigationItem.rightBarButtonItem
        viewController?.present(shareSheet, animated: true)
    }

    func close() {
        viewController?.dismiss(animated: true)
    }
}
