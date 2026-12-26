//
//  PhotoKitMediaList.swift
//  MyAlbums
//

import Photos

/// Reads items straight from a fetch result, which only keeps the ones in use in memory.
struct PhotoKitMediaList: MediaList, @unchecked Sendable {
    // Fetch results never change and may be read from any thread.
    let fetchResult: PHFetchResult<PHAsset>
    let assetCache: PhotoKitAssetCache

    var count: Int { fetchResult.count }

    func item(at index: Int) -> MediaItem {
        let asset = fetchResult.object(at: index)
        assetCache.store(asset)
        return MediaItem(asset: asset)
    }

    func index(ofItemWithID id: String) -> Int? {
        guard let asset = assetCache.asset(withID: id) else { return nil }
        let index = fetchResult.index(of: asset)
        return index == NSNotFound ? nil : index
    }
}

/// Remembers recently used assets, so that they are not looked up in the library again.
final class PhotoKitAssetCache: @unchecked Sendable {
    // NSCache may be used from any thread.
    private let cache = NSCache<NSString, PHAsset>()

    init() {
        cache.countLimit = 2000
    }

    func store(_ asset: PHAsset) {
        cache.setObject(asset, forKey: asset.localIdentifier as NSString)
    }

    func asset(withID id: String) -> PHAsset? {
        if let asset = cache.object(forKey: id as NSString) { return asset }
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject else { return nil }
        store(asset)
        return asset
    }
}

extension MediaItem {
    init(asset: PHAsset) {
        let kind: Kind
        if asset.mediaType == .video {
            kind = .video(duration: asset.duration)
        } else {
            kind = asset.mediaSubtypes.contains(.photoLive) ? .livePhoto : .photo
        }
        self.init(id: asset.localIdentifier, kind: kind, creationDate: asset.creationDate)
    }
}
