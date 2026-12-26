//
//  NetworkService.swift
//  MyAlbums
//

import Foundation

/// Abstracts the network away from the interactors.
protocol NetworkServiceProtocol: Sendable {
    func request<Model: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Model
}
