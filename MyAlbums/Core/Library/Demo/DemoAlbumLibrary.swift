//
//  DemoAlbumLibrary.swift
//  MyAlbums
//

import Combine
import UIKit

/// Albums that do not come from the user's photo library.
///
/// Changes to these albums last until the app is closed.
@MainActor
final class DemoAlbumLibrary: AlbumLibrary {
    private struct StoredAlbum {
        let id: String
        var title: String
        var items: [MediaItem]
    }

    let mediaLoader: any MediaLoading
    let supportsItemSearch: Bool
    private(set) var access: LibraryAccess
    var changes: AnyPublisher<any LibraryChange, Never> { changeSubject.eraseToAnyPublisher() }

    private let provider: DemoContentProviding
    private let accessAfterRequest: LibraryAccess
    private let changeSubject = PassthroughSubject<any LibraryChange, Never>()
    private var albums: [StoredAlbum] = []
    private var owner: UserInfo?
    private var offlineCopyDate: Date?
    private var isEdited = false

    /// - Parameters:
    ///   - access: Tests use other values to act out the permission states of the photo library.
    ///   - accessAfterRequest: What the user "answers" when the app asks for access.
    init(provider: DemoContentProviding,
         mediaLoader: any MediaLoading,
         access: LibraryAccess = .full,
         accessAfterRequest: LibraryAccess = .full,
         supportsItemSearch: Bool = true) {
        self.provider = provider
        self.mediaLoader = mediaLoader
        self.access = access
        self.accessAfterRequest = accessAfterRequest
        self.supportsItemSearch = supportsItemSearch
    }

    func requestAccess() async -> LibraryAccess {
        if access == .notDetermined { access = accessAfterRequest }
        return access
    }

    func presentLimitedAccessPicker(from viewController: UIViewController) {}

    #if DEBUG
    /// Acts out a change that the user makes in Settings.
    func simulateAccess(_ access: LibraryAccess) {
        self.access = access
    }
    #endif

    // MARK: - Reading
    func loadAlbums(isRefresh: Bool) async throws -> AlbumsContent {
        // Loading again would undo the user's changes.
        if !isEdited, isRefresh || albums.isEmpty || offlineCopyDate != nil {
            let (content, isOfflineCopy) = try await provider.loadContent(isRefresh: isRefresh)
            owner = content.owner
            offlineCopyDate = isOfflineCopy ? content.savedAt : nil
            albums = content.albums.map(Self.stored)
        }
        return AlbumsContent(albums: albums.map(Self.album), owner: owner, offlineCopyDate: offlineCopyDate)
    }

    func loadItems(inAlbumWithID albumID: String) async throws -> any MediaList {
        ArrayMediaList(albums[try index(ofAlbumWithID: albumID)].items)
    }

    func loadAllItems() async throws -> any MediaList {
        var knownIDs = Set<String>()
        return ArrayMediaList(albums.flatMap(\.items).filter { knownIDs.insert($0.id).inserted })
    }

    // MARK: - Editing
    @discardableResult
    func createAlbum(title: String) async throws -> String {
        let album = StoredAlbum(id: UUID().uuidString, title: title, items: [])
        albums.insert(album, at: 0)
        publishChange(oldItems: [:])
        return album.id
    }

    func renameAlbum(withID albumID: String, to title: String) async throws {
        albums[try index(ofAlbumWithID: albumID)].title = title
        publishChange(oldItems: [:])
    }

    func deleteAlbum(withID albumID: String) async throws {
        let album = albums.remove(at: try index(ofAlbumWithID: albumID))
        publishChange(oldItems: [album.id: album.items])
    }

    func addItems(withIDs itemIDs: [String], toAlbumWithID albumID: String, at indexes: IndexSet?) async throws {
        let all = Dictionary(albums.flatMap(\.items).map { ($0.id, $0) }) { first, _ in first }
        try editItems(ofAlbumWithID: albumID) { items in
            let newItems = itemIDs.compactMap { all[$0] ?? removedItems[$0] }
                .filter { item in !items.contains { $0.id == item.id } }
            guard let indexes = indexes, indexes.count == newItems.count else {
                items.append(contentsOf: newItems)
                return
            }
            for (index, item) in zip(indexes, newItems) { items.insert(item, at: min(index, items.count)) }
        }
    }

    func removeItems(withIDs itemIDs: [String], fromAlbumWithID albumID: String) async throws {
        try editItems(ofAlbumWithID: albumID) { items in
            for item in items where itemIDs.contains(item.id) { removedItems[item.id] = item }
            items.removeAll { itemIDs.contains($0.id) }
        }
    }

    func moveItem(withID itemID: String, to index: Int, inAlbumWithID albumID: String) async throws {
        try editItems(ofAlbumWithID: albumID) { items in
            guard let oldIndex = items.firstIndex(where: { $0.id == itemID }) else { throw LibraryError.itemNotFound }
            let item = items.remove(at: oldIndex)
            items.insert(item, at: min(index, items.count))
        }
    }

    // MARK: - Private methods
    /// Items that are in no album any more, so that removing them can be undone.
    private var removedItems: [String: MediaItem] = [:]

    private func index(ofAlbumWithID id: String) throws -> Int {
        guard let index = albums.firstIndex(where: { $0.id == id }) else { throw LibraryError.albumNotFound }
        return index
    }

    private func editItems(ofAlbumWithID id: String, _ edit: (inout [MediaItem]) throws -> Void) throws {
        let index = try index(ofAlbumWithID: id)
        let oldItems = albums[index].items
        try edit(&albums[index].items)
        publishChange(oldItems: [id: oldItems])
    }

    private func publishChange(oldItems: [String: [MediaItem]]) {
        isEdited = true
        changeSubject.send(DemoLibraryChange(
            affectedAlbumIDs: Set(oldItems.keys),
            titles: Dictionary(uniqueKeysWithValues: albums.map { ($0.id, $0.title) }),
            newItems: Dictionary(uniqueKeysWithValues: albums.map { ($0.id, $0.items) })))
    }

    private static func stored(_ album: DemoContent.Album) -> StoredAlbum {
        StoredAlbum(id: String(album.id),
                    title: album.title,
                    items: album.photos.map {
                        MediaItem(id: String($0.id), kind: .photo, title: $0.title, remoteURL: $0.url)
                    })
    }

    private static func album(_ album: StoredAlbum) -> Album {
        Album(id: album.id,
              title: album.title,
              kind: .user,
              itemCount: album.items.count,
              cover: album.items.first,
              capabilities: .all)
    }
}

/// Works out what changed by comparing the old and new items.
struct DemoLibraryChange: LibraryChange {
    let affectedAlbumIDs: Set<String>
    let titles: [String: String]
    let newItems: [String: [MediaItem]]

    func title(ofAlbumWithID albumID: String) -> String? {
        titles[albumID]
    }

    func change(for list: any MediaList, inAlbumWithID albumID: String) -> MediaListChange? {
        guard affectedAlbumIDs.contains(albumID) else { return nil }
        guard let items = newItems[albumID] else {
            return MediaListChange(list: ArrayMediaList(), isIncremental: false, isAlbumDeleted: true)
        }
        var change = MediaListChange(list: ArrayMediaList(items))
        let oldItems = (0..<list.count).map(list.item)
        for step in items.difference(from: oldItems) {
            switch step {
            case .remove(let offset, _, _): change.removed.insert(offset)
            case .insert(let offset, _, _): change.inserted.insert(offset)
            }
        }
        return change
    }
}
