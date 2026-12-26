//
//  RootWireFrame.swift
//  MyAlbums
//

import UIKit

/// Lets a screen switch between the user's photos and the demo.
@MainActor
protocol LibrarySwitching: AnyObject {
    func use(_ source: LibrarySource)
}

/// Decides what the window shows: the welcome screen, or the albums next to their photos.
@MainActor
final class RootWireFrame: LibrarySwitching {
    private let window: UIWindow
    private let services: AppServices

    init(window: UIWindow, services: AppServices) {
        self.window = window
        self.services = services
    }

    func start() {
        if let source = services.settings.source {
            window.rootViewController = makeAlbums(for: source)
        } else {
            window.rootViewController = WelcomeModule.build(photoLibrary: services.photoLibrary, switcher: self)
        }
        window.makeKeyAndVisible()
    }

    func use(_ source: LibrarySource) {
        services.settings.source = source
        window.rootViewController = makeAlbums(for: source)
        UIAccessibility.post(notification: .screenChanged, argument: nil)
    }

    private func makeAlbums(for source: LibrarySource) -> UIViewController {
        let albums = AlbumsModule.build(library: services.library(for: source), source: source, switcher: self)
        let navigationController = UINavigationController(rootViewController: albums)
        navigationController.navigationBar.prefersLargeTitles = true

        let placeholder = UIViewController()
        placeholder.view = EmptyLabel(message: String(localized: "Choose an album to see its photos."))
        placeholder.view.backgroundColor = .systemBackground

        let splitViewController = UISplitViewController(style: .doubleColumn)
        splitViewController.preferredDisplayMode = .oneBesideSecondary
        splitViewController.setViewController(navigationController, for: .primary)
        splitViewController.setViewController(placeholder, for: .secondary)
        splitViewController.delegate = self
        return splitViewController
    }
}

// MARK: - UISplitViewControllerDelegate
extension RootWireFrame: @preconcurrency UISplitViewControllerDelegate {
    /// On the iPhone the app starts with the albums and not with the empty photos column.
    func splitViewController(
        _ splitViewController: UISplitViewController,
        topColumnForCollapsingToProposedTopColumn proposedTopColumn: UISplitViewController.Column
    ) -> UISplitViewController.Column {
        let secondary = splitViewController.viewController(for: .secondary)
        let root = (secondary as? UINavigationController)?.viewControllers.first ?? secondary
        return root is AlbumPhotosViewController ? .secondary : .primary
    }
}
