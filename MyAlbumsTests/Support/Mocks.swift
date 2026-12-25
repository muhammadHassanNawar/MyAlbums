//
//  Mocks.swift
//  MyAlbumsTests
//

import Foundation
@testable import MyAlbums

struct TestError: LocalizedError {
    var errorDescription: String? { "Test error" }
}

final class ProfileInteractorMock: ProfileInteractorProtocol {
    var userResult: Result<User, Error> = .success(.fixture())
    var albumsResult: Result<[Album], Error> = .success([])

    func loadUser(id: Int) async throws -> User { try userResult.get() }
    func loadAlbums(userID: Int) async throws -> [Album] { try albumsResult.get() }
}

final class AlbumPhotosInteractorMock: AlbumPhotosInteractorProtocol {
    var result: Result<[Photo], Error> = .success([])

    func loadPhotos(albumID: Int) async throws -> [Photo] { try result.get() }
}

@MainActor
final class ProfileWireFrameMock: ProfileWireFrameProtocol {
    private(set) var shownAlbums: [Album] = []

    func showPhotos(of album: Album) { shownAlbums.append(album) }
}

@MainActor
final class AlbumPhotosWireFrameMock: AlbumPhotosWireFrameProtocol {
    private(set) var shownPhotos: [Photo] = []

    func showDetails(of photo: Photo) { shownPhotos.append(photo) }
}

@MainActor
final class PhotoDetailsWireFrameMock: PhotoDetailsWireFrameProtocol {
    private(set) var sharedURLs: [URL] = []
    private(set) var dismissCount = 0

    func showShareSheet(for url: URL) { sharedURLs.append(url) }
    func dismiss() { dismissCount += 1 }
}

// MARK: - Fixtures
extension User {
    static func fixture() -> User {
        User(id: 1,
             name: "Leanne Graham",
             address: Address(street: "Kulas Light", suite: "Apt. 556", city: "Gwenborough", zipcode: "92998-3874"))
    }
}

extension Photo {
    static func fixture(title: String) -> Photo {
        let slug = title.lowercased().replacingOccurrences(of: " ", with: "-")
        return Photo(title: title,
                     url: URL(string: "https://example.com/\(slug)/600")!,
                     thumbnailUrl: URL(string: "https://example.com/\(slug)/150")!)
    }
}
