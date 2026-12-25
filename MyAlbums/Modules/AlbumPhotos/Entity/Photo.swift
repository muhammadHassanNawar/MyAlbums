//
//  Photo.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation

struct Photo: Decodable, Equatable {
    let title: String
    let url: URL
    let thumbnailUrl: URL
}
