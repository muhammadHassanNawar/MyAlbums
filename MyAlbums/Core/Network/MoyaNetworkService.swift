//
//  MoyaNetworkService.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation
import Moya

final class MoyaNetworkService: NetworkServiceProtocol {
    private let provider: MoyaProvider<AlbumsAPI>

    init(configuration: URLSessionConfiguration = .default) {
        let session = Session(configuration: configuration, startRequestsImmediately: false)
        var plugins: [PluginType] = [HTTP3Plugin()]
        #if DEBUG
        plugins.append(NetworkLoggerPlugin())
        #endif
        provider = MoyaProvider(session: session, plugins: plugins)
    }

    func request<Model: Decodable>(_ endpoint: AlbumsAPI) async throws -> Model {
        let data = try await data(for: endpoint)
        do {
            return try JSONDecoder().decode(Model.self, from: data)
        } catch {
            throw NetworkError.invalidResponse
        }
    }

    private func data(for endpoint: AlbumsAPI) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            provider.request(endpoint) { result in
                switch result {
                case .success(let response):
                    continuation.resume(returning: response.data)
                case .failure(let error):
                    continuation.resume(throwing: Self.networkError(from: error))
                }
            }
        }
    }

    private static func networkError(from error: MoyaError) -> NetworkError {
        guard let statusCode = error.response?.statusCode else { return .connection }
        return .server(statusCode: statusCode)
    }
}

/// Tries HTTP/3 first, which the API supports. Some networks reset TCP connections to the API's
/// host, and the app cannot load anything there without this. URLSession falls back to TCP when
/// HTTP/3 is not available.
private struct HTTP3Plugin: PluginType {
    func prepare(_ request: URLRequest, target: TargetType) -> URLRequest {
        var request = request
        request.assumesHTTP3Capable = true
        return request
    }
}
