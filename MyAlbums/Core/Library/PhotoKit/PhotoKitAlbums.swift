//
//  PhotoKitAlbums.swift
//  MyAlbums
//

import Photos

/// Reads albums from the photo library. The async functions run in the background.
enum PhotoKitAlbums {
    /// The system's albums worth showing, in this order. Empty ones are left out.
    private static let smartAlbums: [PHAssetCollectionSubtype] = [
        .smartAlbumUserLibrary, .smartAlbumFavorites, .smartAlbumVideos, .smartAlbumLivePhotos,
        .smartAlbumSelfPortraits, .smartAlbumPanoramas, .smartAlbumScreenshots, .smartAlbumSlomoVideos
    ]

    static func fetchAll() async -> [Album] {
        var albums = smartAlbums.compactMap { subtype -> Album? in
            let result = PHAssetCollection.fetchAssetCollections(with: .smartAlbum, subtype: subtype, options: nil)
            guard let collection = result.firstObject else { return nil }
            let album = album(from: collection)
            return album.itemCount > 0 || subtype == .smartAlbumUserLibrary ? album : nil
        }
        PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: nil)
            .enumerateObjects { collection, _, _ in albums.append(album(from: collection)) }
        return albums
    }

    static func fetchItems(inAlbumWithID albumID: String,
                           assetCache: PhotoKitAssetCache) async throws -> PhotoKitMediaList {
        guard let collection = collection(withID: albumID) else { throw LibraryError.albumNotFound }
        let result = PHAsset.fetchAssets(in: collection, options: options(for: collection))
        return PhotoKitMediaList(fetchResult: result, assetCache: assetCache)
    }

    static func fetchAllItems(assetCache: PhotoKitAssetCache) async -> PhotoKitMediaList {
        PhotoKitMediaList(fetchResult: PHAsset.fetchAssets(with: newestFirst()), assetCache: assetCache)
    }

    static func collection(withID id: String) -> PHAssetCollection? {
        PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject
    }

    private static func album(from collection: PHAssetCollection) -> Album {
        let items = PHAsset.fetchAssets(in: collection, options: options(for: collection))
        return Album(id: collection.localIdentifier,
                     title: collection.localizedTitle ?? "",
                     kind: collection.assetCollectionType == .album ? .user : .smart,
                     itemCount: items.count,
                     cover: items.firstObject.map(MediaItem.init),
                     capabilities: capabilities(of: collection))
    }

    /// The user's own albums keep their order. The system's albums show the newest photos first.
    private static func options(for collection: PHAssetCollection) -> PHFetchOptions? {
        collection.assetCollectionType == .album ? nil : newestFirst()
    }

    private static func newestFirst() -> PHFetchOptions {
        let options = PHFetchOptions()
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        return options
    }

    private static func capabilities(of collection: PHAssetCollection) -> AlbumCapabilities {
        let operations: [(PHCollectionEditOperation, AlbumCapabilities)] = [
            (.rename, .rename), (.delete, .delete), (.addContent, .addItems),
            (.removeContent, .removeItems), (.rearrangeContent, .reorder)
        ]
        return operations.reduce(into: []) { capabilities, operation in
            if collection.canPerform(operation.0) { capabilities.insert(operation.1) }
        }
    }
}
