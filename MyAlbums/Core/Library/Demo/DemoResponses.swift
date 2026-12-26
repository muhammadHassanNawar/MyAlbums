//
//  DemoResponses.swift
//  MyAlbums
//

import Foundation

/// The parts of the demo server's answers that the app uses.
struct UserResponse: Decodable, Equatable, Sendable {
    struct Address: Decodable, Equatable, Sendable {
        let street: String?
        let suite: String?
        let city: String?
        let zipcode: String?

        /// The available parts of the address, separated by commas.
        var fullAddress: String {
            [street, suite, city, zipcode]
                .compactMap { $0 }
                .filter { !$0.isEmpty }
                .joined(separator: ", ")
        }
    }

    let id: Int
    let name: String
    let address: Address
}

struct AlbumResponse: Decodable, Equatable, Sendable {
    let id: Int
    let title: String
}

struct PhotoResponse: Decodable, Equatable, Sendable {
    let albumId: Int
    let id: Int
    let title: String
    let url: URL
}
