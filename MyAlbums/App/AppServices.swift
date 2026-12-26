//
//  AppServices.swift
//  MyAlbums
//

import Foundation

/// The services that live as long as the app. Created once at launch and passed to the modules.
@MainActor
struct AppServices {
    let photoLibrary: any AlbumLibrary
    let demoLibrary: any AlbumLibrary
    let settings: LibrarySettings

    static func make() -> AppServices {
        #if DEBUG
        if let scenario = SampleScenario.current { return scenario.makeServices() }
        #endif
        return live()
    }

    private static func live() -> AppServices {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let provider = DemoContentProvider(networkService: URLSessionNetworkService(),
                                           store: DemoContent.store(in: caches))
        return AppServices(photoLibrary: PhotoKitAlbumLibrary(),
                           demoLibrary: DemoAlbumLibrary(provider: provider, mediaLoader: DemoMediaLoader()),
                           settings: LibrarySettings(defaults: .standard))
    }

    func library(for source: LibrarySource) -> any AlbumLibrary {
        switch source {
        case .photos: return photoLibrary
        case .demo: return demoLibrary
        }
    }
}
