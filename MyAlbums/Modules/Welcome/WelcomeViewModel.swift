//
//  WelcomeViewModel.swift
//  MyAlbums
//

import Foundation

@MainActor
final class WelcomeViewModel {
    private let photoLibrary: any AlbumLibrary
    private weak var switcher: LibrarySwitching?

    init(photoLibrary: any AlbumLibrary, switcher: LibrarySwitching) {
        self.photoLibrary = photoLibrary
        self.switcher = switcher
    }

    /// Asks the system for access. Whatever the user answers, the albums screen knows what to show.
    func choosePhotos() async {
        _ = await photoLibrary.requestAccess()
        switcher?.use(.photos)
    }

    func chooseDemo() {
        switcher?.use(.demo)
    }
}
