//
//  PhotoKitAlbumLibrary.swift
//  MyAlbums
//

import Combine
import Photos
import PhotosUI
import UIKit

/// The user's own photo library. Everything stays on the device.
@MainActor
final class PhotoKitAlbumLibrary: NSObject, AlbumLibrary {
    var mediaLoader: any MediaLoading { photoKitLoader }
    let supportsItemSearch = false
    var changes: AnyPublisher<any LibraryChange, Never> { changeSubject.eraseToAnyPublisher() }

    var access: LibraryAccess {
        LibraryAccess(PHPhotoLibrary.authorizationStatus(for: .readWrite))
    }

    private let assetCache = PhotoKitAssetCache()
    private let photoKitLoader: PhotoKitMediaLoader
    private let changeSubject = PassthroughSubject<any LibraryChange, Never>()
    private var isObserving = false

    override init() {
        photoKitLoader = PhotoKitMediaLoader(assetCache: assetCache)
        super.init()
    }

    func requestAccess() async -> LibraryAccess {
        LibraryAccess(await PHPhotoLibrary.requestAuthorization(for: .readWrite))
    }

    func presentLimitedAccessPicker(from viewController: UIViewController) {
        PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: viewController)
    }

    // MARK: - Reading
    func loadAlbums(isRefresh: Bool) async throws -> AlbumsContent {
        try prepareForReading()
        return AlbumsContent(albums: await PhotoKitAlbums.fetchAll())
    }

    func loadItems(inAlbumWithID albumID: String) async throws -> any MediaList {
        try prepareForReading()
        return try await PhotoKitAlbums.fetchItems(inAlbumWithID: albumID, assetCache: assetCache)
    }

    func loadAllItems() async throws -> any MediaList {
        try prepareForReading()
        return await PhotoKitAlbums.fetchAllItems(assetCache: assetCache)
    }

    // MARK: - Editing
    @discardableResult
    func createAlbum(title: String) async throws -> String {
        try prepareForReading()
        return try await PhotoKitEditor.createAlbum(title: title)
    }

    func renameAlbum(withID albumID: String, to title: String) async throws {
        try await PhotoKitEditor.renameAlbum(withID: albumID, to: title)
    }

    func deleteAlbum(withID albumID: String) async throws {
        try await PhotoKitEditor.deleteAlbum(withID: albumID)
    }

    func addItems(withIDs itemIDs: [String], toAlbumWithID albumID: String, at indexes: IndexSet?) async throws {
        try await PhotoKitEditor.addItems(withIDs: itemIDs, toAlbumWithID: albumID, at: indexes)
    }

    func removeItems(withIDs itemIDs: [String], fromAlbumWithID albumID: String) async throws {
        try await PhotoKitEditor.removeItems(withIDs: itemIDs, fromAlbumWithID: albumID)
    }

    func moveItem(withID itemID: String, to index: Int, inAlbumWithID albumID: String) async throws {
        try await PhotoKitEditor.moveItem(withID: itemID, to: index, inAlbumWithID: albumID)
    }

    // MARK: - Private methods
    /// Observing before the user gave access would show the permission question too early.
    private func prepareForReading() throws {
        guard access.allowsReading else { throw LibraryError.accessDenied }
        guard !isObserving else { return }
        isObserving = true
        PHPhotoLibrary.shared().register(self)
    }
}

// MARK: - PHPhotoLibraryChangeObserver
extension PhotoKitAlbumLibrary: PHPhotoLibraryChangeObserver {
    /// The system calls this on a background queue.
    nonisolated func photoLibraryDidChange(_ changeInstance: PHChange) {
        let change = UncheckedSendableBox(changeInstance)
        Task { @MainActor in
            changeSubject.send(PhotoKitLibraryChange(change: change.value))
        }
    }
}

struct PhotoKitLibraryChange: LibraryChange {
    let change: PHChange

    func title(ofAlbumWithID albumID: String) -> String? {
        PhotoKitAlbums.collection(withID: albumID)?.localizedTitle
    }

    func change(for list: any MediaList, inAlbumWithID albumID: String) -> MediaListChange? {
        guard let list = list as? PhotoKitMediaList else { return nil }
        guard PhotoKitAlbums.collection(withID: albumID) != nil else {
            return MediaListChange(list: ArrayMediaList(), isIncremental: false, isAlbumDeleted: true)
        }
        guard let details = change.changeDetails(for: list.fetchResult) else { return nil }
        let newList = PhotoKitMediaList(fetchResult: details.fetchResultAfterChanges, assetCache: list.assetCache)
        details.changedObjects.forEach(list.assetCache.store)
        return MediaListChange(list: newList,
                               removed: details.removedIndexes ?? [],
                               inserted: details.insertedIndexes ?? [],
                               updated: details.changedIndexes ?? [],
                               isIncremental: details.hasIncrementalChanges && !details.hasMoves)
    }
}

extension LibraryAccess {
    init(_ status: PHAuthorizationStatus) {
        switch status {
        case .authorized: self = .full
        case .limited: self = .limited
        case .denied: self = .denied
        case .restricted: self = .restricted
        case .notDetermined: self = .notDetermined
        @unknown default: self = .denied
        }
    }
}
