//
//  Endpoint.swift
//  MyAlbums
//

import Foundation

/// A request the app can make, relative to the server's address.
struct Endpoint: Equatable, Sendable {
    let path: String
    let queryItems: [URLQueryItem]

    static func user(id: Int) -> Endpoint {
        Endpoint(path: "/users/\(id)", queryItems: [])
    }

    static func albums(userID: Int) -> Endpoint {
        Endpoint(path: "/albums", queryItems: [URLQueryItem(name: "userId", value: String(userID))])
    }

    static func photos(albumIDs: [Int]) -> Endpoint {
        Endpoint(path: "/photos",
                 queryItems: albumIDs.map { URLQueryItem(name: "albumId", value: String($0)) })
    }
}
