//
//  User.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation

struct User: Decodable, Equatable, Sendable {
    let id: Int
    let name: String
    let address: Address
}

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
