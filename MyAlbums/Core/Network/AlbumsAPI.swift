//
//  AlbumsAPI.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation
import Moya

/// The endpoints the app uses.
enum AlbumsAPI {
    case user(id: Int)
    case albums(userID: Int)
    case photos(albumID: Int)
}

// MARK: - TargetType
extension AlbumsAPI: TargetType {
    var baseURL: URL {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com") else {
            preconditionFailure("The base URL is a constant and must be valid")
        }
        return url
    }

    var path: String {
        switch self {
        case .user(let id): return "/users/\(id)"
        case .albums: return "/albums"
        case .photos: return "/photos"
        }
    }

    var method: Moya.Method { .get }

    var task: Moya.Task {
        switch self {
        case .user:
            return .requestPlain
        case .albums(let userID):
            return .requestParameters(parameters: ["userId": userID], encoding: URLEncoding.queryString)
        case .photos(let albumID):
            return .requestParameters(parameters: ["albumId": albumID], encoding: URLEncoding.queryString)
        }
    }

    var headers: [String: String]? { nil }

    var validationType: ValidationType { .successCodes }
}
