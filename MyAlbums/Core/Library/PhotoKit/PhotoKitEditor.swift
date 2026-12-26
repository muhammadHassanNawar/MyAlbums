//
//  PhotoKitEditor.swift
//  MyAlbums
//

import Photos

/// Changes albums of the photo library. It never deletes photos.
enum PhotoKitEditor {
    static func createAlbum(title: String) async throws -> String {
        let identifier = IdentifierBox()
        try await perform {
            let request = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: title)
            identifier.value = request.placeholderForCreatedAssetCollection.localIdentifier
        }
        return identifier.value
    }

    static func renameAlbum(withID albumID: String, to title: String) async throws {
        try check(.rename, forAlbumWithID: albumID)
        try await perform {
            guard let collection = PhotoKitAlbums.collection(withID: albumID) else { return }
            PHAssetCollectionChangeRequest(for: collection)?.title = title
        }
    }

    /// The system asks the user to confirm this.
    static func deleteAlbum(withID albumID: String) async throws {
        try check(.delete, forAlbumWithID: albumID)
        try await perform {
            guard let collection = PhotoKitAlbums.collection(withID: albumID) else { return }
            PHAssetCollectionChangeRequest.deleteAssetCollections([collection] as NSArray)
        }
    }

    static func addItems(withIDs itemIDs: [String],
                         toAlbumWithID albumID: String,
                         at indexes: IndexSet?) async throws {
        try check(.addContent, forAlbumWithID: albumID)
        try await editItems(ofAlbumWithID: albumID) { request, _ in
            let assets = assets(withIDs: itemIDs)
            if let indexes = indexes, indexes.count == assets.count {
                request.insertAssets(assets as NSArray, at: indexes)
            } else {
                request.addAssets(assets as NSArray)
            }
        }
    }

    static func removeItems(withIDs itemIDs: [String], fromAlbumWithID albumID: String) async throws {
        try check(.removeContent, forAlbumWithID: albumID)
        try await editItems(ofAlbumWithID: albumID) { request, _ in
            request.removeAssets(assets(withIDs: itemIDs) as NSArray)
        }
    }

    static func moveItem(withID itemID: String, to index: Int, inAlbumWithID albumID: String) async throws {
        try check(.rearrangeContent, forAlbumWithID: albumID)
        try await editItems(ofAlbumWithID: albumID) { request, items in
            guard let asset = assets(withIDs: [itemID]).first else { return }
            let oldIndex = items.index(of: asset)
            guard oldIndex != NSNotFound else { return }
            request.moveAssets(at: IndexSet(integer: oldIndex), to: index)
        }
    }

    // MARK: - Private methods
    private final class IdentifierBox: @unchecked Sendable {
        // Written once inside the change block, and read after the block has finished.
        var value = ""
    }

    private static func check(_ operation: PHCollectionEditOperation, forAlbumWithID albumID: String) throws {
        guard let collection = PhotoKitAlbums.collection(withID: albumID) else { throw LibraryError.albumNotFound }
        guard collection.canPerform(operation) else { throw LibraryError.changeNotAllowed }
    }

    /// The fetch keeps no order, so the assets are put back in the order of the identifiers.
    private static func assets(withIDs ids: [String]) -> [PHAsset] {
        var assets: [String: PHAsset] = [:]
        PHAsset.fetchAssets(withLocalIdentifiers: ids, options: nil)
            .enumerateObjects { asset, _, _ in assets[asset.localIdentifier] = asset }
        return ids.compactMap { assets[$0] }
    }

    private static func editItems(
        ofAlbumWithID albumID: String,
        _ edit: @escaping @Sendable (PHAssetCollectionChangeRequest, PHFetchResult<PHAsset>) -> Void
    ) async throws {
        try await perform {
            guard let collection = PhotoKitAlbums.collection(withID: albumID) else { return }
            let items = PHAsset.fetchAssets(in: collection, options: nil)
            guard let request = PHAssetCollectionChangeRequest(for: collection, assets: items) else { return }
            edit(request, items)
        }
    }

    private static func perform(_ changes: @escaping @Sendable () -> Void) async throws {
        do {
            try await PHPhotoLibrary.shared().performChanges(changes)
        } catch {
            throw translate(error)
        }
    }

    /// Turns the system's error codes into messages that say what to do.
    static func translate(_ error: Error) -> Error {
        guard let code = (error as? PHPhotosError)?.code else { return LibraryError.changeFailed }
        switch code {
        case .userCancelled: return CancellationError()
        case .accessUserDenied, .accessRestricted: return LibraryError.accessDenied
        case .notEnoughSpace: return LibraryError.notEnoughStorage
        case .networkAccessRequired, .networkError: return LibraryError.cloudUnavailable
        case .identifierNotFound: return LibraryError.itemNotFound
        default: return LibraryError.changeFailed
        }
    }
}
