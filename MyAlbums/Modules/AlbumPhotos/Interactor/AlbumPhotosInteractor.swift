//
//  AlbumPhotosInteractor.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Foundation

protocol AlbumPhotosInteractorProtocol {
    func loadPhotos(albumID: Int) async throws -> [Photo]
}

final class AlbumPhotosInteractor: AlbumPhotosInteractorProtocol {
    private let networkService: NetworkServiceProtocol

    init(networkService: NetworkServiceProtocol = MoyaNetworkService()) {
        self.networkService = networkService
    }

    func loadPhotos(albumID: Int) async throws -> [Photo] {
        try await networkService.request(.photos(albumID: albumID))
    }
}
