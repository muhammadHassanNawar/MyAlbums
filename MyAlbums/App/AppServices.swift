//
//  AppServices.swift
//  MyAlbums
//

import Foundation

/// The services that live as long as the app. Created once at launch and passed to the modules.
@MainActor
struct AppServices {
    let demoLibrary: any AlbumLibrary

    static func live() -> AppServices {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let provider = DemoContentProvider(networkService: URLSessionNetworkService(),
                                           store: DemoContent.store(in: caches))
        return AppServices(demoLibrary: DemoAlbumLibrary(provider: provider, mediaLoader: DemoMediaLoader()))
    }
}
