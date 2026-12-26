//
//  DemoContentProvider.swift
//  MyAlbums
//

import Foundation

protocol DemoContentProviding: Sendable {
    /// - Returns: The content, and true when it is an offline copy because the download failed.
    func loadContent(isRefresh: Bool) async throws -> (content: DemoContent, isOfflineCopy: Bool)
}

/// Downloads the demo albums and keeps a copy for offline use.
struct DemoContentProvider: DemoContentProviding {
    /// How long the copy is used without asking the server again.
    static let maximumAge: TimeInterval = 24 * 60 * 60
    private static let userID = 1

    let networkService: NetworkServiceProtocol
    let store: VersionedFileStore<DemoContent>
    var now: @Sendable () -> Date = { Date() }

    func loadContent(isRefresh: Bool) async throws -> (content: DemoContent, isOfflineCopy: Bool) {
        let copy = store.load()
        if let copy = copy, !isRefresh, now().timeIntervalSince(copy.savedAt) < Self.maximumAge {
            return (copy, false)
        }
        do {
            let content = try await download()
            // The app works without the copy, for example when the storage is full.
            try? store.save(content)
            return (content, false)
        } catch is CancellationError {
            throw CancellationError()
        } catch {
            guard let copy = copy else { throw error }
            return (copy, true)
        }
    }

    private func download() async throws -> DemoContent {
        async let user: UserResponse = networkService.request(.user(id: Self.userID))
        async let albums: [AlbumResponse] = networkService.request(.albums(userID: Self.userID))
        let photos: [PhotoResponse] = try await networkService.request(.photos(albumIDs: albums.map(\.id)))
        let photosByAlbum = Dictionary(grouping: photos, by: \.albumId)
        return try await DemoContent(
            owner: UserInfo(name: user.name, address: user.address.fullAddress),
            albums: albums.map { album in
                DemoContent.Album(id: album.id,
                                  title: album.title,
                                  photos: (photosByAlbum[album.id] ?? []).map {
                                      DemoContent.Photo(id: $0.id, title: $0.title, url: $0.url)
                                  })
            },
            savedAt: now())
    }
}
