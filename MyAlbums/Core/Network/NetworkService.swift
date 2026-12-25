//
//  NetworkService.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation

/// Abstracts the networking library away from the interactors.
protocol NetworkServiceProtocol {
    func request<Model: Decodable>(_ endpoint: AlbumsAPI) async throws -> Model
}
