//
//  Album.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation

struct Album: Decodable, Equatable, Sendable {
    let id: Int
    let title: String
}
