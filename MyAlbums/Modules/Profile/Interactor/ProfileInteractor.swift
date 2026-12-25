//
//  ProfileInteractor.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation

protocol ProfileInteractorProtocol {
    func loadUser(id: Int) async throws -> User
    func loadAlbums(userID: Int) async throws -> [Album]
}

final class ProfileInteractor: ProfileInteractorProtocol {
    private let networkService: NetworkServiceProtocol

    init(networkService: NetworkServiceProtocol = MoyaNetworkService()) {
        self.networkService = networkService
    }

    func loadUser(id: Int) async throws -> User {
        try await networkService.request(.user(id: id))
    }

    func loadAlbums(userID: Int) async throws -> [Album] {
        try await networkService.request(.albums(userID: userID))
    }
}
