//
//  AlbumsWireFrame.swift
//  MyAlbums
//

import UIKit

@MainActor
protocol AlbumsWireFrameProtocol: AnyObject {
    func showPhotos(of album: Album)
    /// Lets the user share more photos with the app, when access is limited.
    func showLimitedAccessPicker()
    func openSettings()
    func use(_ source: LibrarySource)
    func showPrivacy()
}

@MainActor
final class AlbumsWireFrame: AlbumsWireFrameProtocol {
    weak var viewController: UIViewController?

    private let library: any AlbumLibrary
    private weak var switcher: LibrarySwitching?

    init(library: any AlbumLibrary, switcher: LibrarySwitching?) {
        self.library = library
        self.switcher = switcher
    }

    func showPhotos(of album: Album) {
        let photosViewController = AlbumPhotosModule.build(album: album, library: library)
        guard let splitViewController = viewController?.splitViewController else {
            viewController?.navigationController?.pushViewController(photosViewController, animated: true)
            return
        }
        splitViewController.setViewController(photosViewController, for: .secondary)
        splitViewController.show(.secondary)
    }

    func showLimitedAccessPicker() {
        guard let viewController = viewController else { return }
        library.presentLimitedAccessPicker(from: viewController)
    }

    func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    func use(_ source: LibrarySource) {
        switcher?.use(source)
    }

    func showPrivacy() {
        let privacyViewController = PrivacyViewController()
        viewController?.present(UINavigationController(rootViewController: privacyViewController), animated: true)
    }
}
