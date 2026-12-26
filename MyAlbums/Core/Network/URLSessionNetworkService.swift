//
//  URLSessionNetworkService.swift
//  MyAlbums
//

import Foundation

/// Loads and decodes JSON with URLSession. Cancelling the calling task also cancels the request.
struct URLSessionNetworkService: NetworkServiceProtocol {
    private let host: String
    private let session: URLSession

    init(host: String = "jsonplaceholder.typicode.com", configuration: URLSessionConfiguration = .default) {
        self.host = host
        self.session = URLSession(configuration: configuration)
    }

    func request<Model: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Model {
        let data = try await data(for: endpoint)
        do {
            return try JSONDecoder().decode(Model.self, from: data)
        } catch {
            throw NetworkError.invalidResponse
        }
    }

    private func data(for endpoint: Endpoint) async throws -> Data {
        guard let url = url(for: endpoint) else { throw NetworkError.unexpected }
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: URLRequest(url: url))
        } catch {
            throw NetworkError.map(error)
        }
        guard let statusCode = (response as? HTTPURLResponse)?.statusCode else { throw NetworkError.unexpected }
        guard 200..<300 ~= statusCode else { throw NetworkError.server(statusCode: statusCode) }
        return data
    }

    private func url(for endpoint: Endpoint) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = host
        components.path = endpoint.path
        components.queryItems = endpoint.queryItems.isEmpty ? nil : endpoint.queryItems
        return components.url
    }
}
