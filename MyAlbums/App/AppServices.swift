//
//  AppServices.swift
//  MyAlbums
//

import Foundation

/// The services that live as long as the app. Created once at launch and passed to the modules.
struct AppServices {
    let networkService: NetworkServiceProtocol

    static func live() -> AppServices {
        AppServices(networkService: URLSessionNetworkService())
    }
}
