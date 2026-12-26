//
//  WelcomeModule.swift
//  MyAlbums
//

import UIKit

/// Builds the first screen, which explains why the app asks for access to photos.
@MainActor
enum WelcomeModule {
    static func build(photoLibrary: any AlbumLibrary, switcher: LibrarySwitching) -> UIViewController {
        let viewModel = WelcomeViewModel(photoLibrary: photoLibrary, switcher: switcher)
        return WelcomeViewController(viewModel: viewModel)
    }
}
