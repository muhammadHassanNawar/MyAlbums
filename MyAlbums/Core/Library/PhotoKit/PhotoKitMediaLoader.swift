//
//  PhotoKitMediaLoader.swift
//  MyAlbums
//

import AVFoundation
import Combine
import Photos
import UIKit

/// Loads thumbnails and originals from the photo library, and from iCloud when they are not on the device.
@MainActor
final class PhotoKitMediaLoader: MediaLoading {
    private enum Constants {
        /// Larger images would use hundreds of megabytes without looking sharper on screen.
        static let maximumViewerSide = 4096
        static let preparedItems = 4
    }

    private let manager = PHCachingImageManager()
    private let assetCache: PhotoKitAssetCache
    private var preparedAssets: [PHAsset] = []

    init(assetCache: PhotoKitAssetCache) {
        self.assetCache = assetCache
        // Fast scrolling would otherwise fill the cache with full-quality images.
        manager.allowsCachingHighQualityImages = false
    }

    // MARK: - Thumbnails
    func loadThumbnail(for item: MediaItem,
                       pixels: CGFloat,
                       completion: @escaping @MainActor (UIImage?) -> Void) -> AnyCancellable {
        guard let asset = assetCache.asset(withID: item.id) else {
            completion(nil)
            return AnyCancellable {}
        }
        let request = manager.requestImage(for: asset,
                                           targetSize: CGSize(width: pixels, height: pixels),
                                           contentMode: .aspectFill,
                                           options: Self.thumbnailOptions()) { @Sendable image, _ in
            Self.onMain { completion(image) }
        }
        return AnyCancellable { [manager] in manager.cancelImageRequest(request) }
    }

    func startPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {
        manager.startCachingImages(for: items.compactMap { assetCache.asset(withID: $0.id) },
                                   targetSize: CGSize(width: pixels, height: pixels),
                                   contentMode: .aspectFill,
                                   options: Self.thumbnailOptions())
    }

    func stopPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {
        manager.stopCachingImages(for: items.compactMap { assetCache.asset(withID: $0.id) },
                                  targetSize: CGSize(width: pixels, height: pixels),
                                  contentMode: .aspectFill,
                                  options: Self.thumbnailOptions())
    }

    // MARK: - Viewer
    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error> {
        AsyncThrowingStream { continuation in
            guard let asset = assetCache.asset(withID: item.id) else {
                continuation.finish(throwing: LibraryError.itemNotFound)
                return
            }
            let request: PHImageRequestID
            switch item.kind {
            case .photo: request = requestImage(of: asset, continuation)
            case .livePhoto: request = requestLivePhoto(of: asset, continuation)
            case .video: request = requestVideo(of: asset, continuation)
            }
            continuation.onTermination = { [manager] _ in manager.cancelImageRequest(request) }
        }
    }

    func prepareContent(for item: MediaItem) {
        guard let asset = assetCache.asset(withID: item.id), asset.mediaType == .image else { return }
        let options = Self.viewerOptions(progress: nil)
        // A neighbour may never be opened, so it is not downloaded from iCloud ahead of time.
        options.isNetworkAccessAllowed = false
        let size = Self.viewerSize(of: asset)
        manager.startCachingImages(for: [asset], targetSize: size, contentMode: .aspectFit, options: options)
        preparedAssets.append(asset)
        guard preparedAssets.count > Constants.preparedItems else { return }
        let oldest = preparedAssets.removeFirst()
        manager.stopCachingImages(for: [oldest],
                                  targetSize: Self.viewerSize(of: oldest),
                                  contentMode: .aspectFit,
                                  options: options)
    }

    func exportFile(for item: MediaItem) async throws -> URL {
        guard let asset = assetCache.asset(withID: item.id) else { throw LibraryError.itemNotFound }
        let resources = PHAssetResource.assetResources(for: asset)
        // The edited version comes first, if there is one.
        let isVideo = asset.mediaType == .video
        let types: [PHAssetResourceType] = isVideo ? [.fullSizeVideo, .video] : [.fullSizePhoto, .photo]
        guard let resource = types.lazy.compactMap({ type in resources.first { $0.type == type } }).first else {
            throw LibraryError.photoUnavailable
        }
        let fileURL = try TemporaryFiles.makeURL(fileName: resource.originalFilename)
        let options = PHAssetResourceRequestOptions()
        options.isNetworkAccessAllowed = true
        do {
            try await PHAssetResourceManager.default().writeData(for: resource, toFile: fileURL, options: options)
        } catch {
            throw Self.translate(error, isInCloud: true)
        }
        return fileURL
    }

    // MARK: - Requests
    private typealias Continuation = AsyncThrowingStream<MediaContentEvent, Error>.Continuation

    private func requestImage(of asset: PHAsset, _ continuation: Continuation) -> PHImageRequestID {
        let options = Self.viewerOptions { continuation.yield(.progress($0)) }
        return manager.requestImage(for: asset,
                                    targetSize: Self.viewerSize(of: asset),
                                    contentMode: .aspectFit,
                                    options: options) { @Sendable image, info in
            guard let image = image else { return Self.finish(continuation, info) }
            if Self.isPreview(info) {
                continuation.yield(.preview(image))
            } else {
                continuation.yield(.content(.image(image)))
                continuation.finish()
            }
        }
    }

    private func requestLivePhoto(of asset: PHAsset, _ continuation: Continuation) -> PHImageRequestID {
        let options = PHLivePhotoRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = true
        options.progressHandler = { @Sendable fraction, _, _, _ in continuation.yield(.progress(fraction)) }
        requestPreview(of: asset, continuation)
        return manager.requestLivePhoto(for: asset,
                                        targetSize: Self.viewerSize(of: asset),
                                        contentMode: .aspectFit,
                                        options: options) { @Sendable livePhoto, info in
            guard let livePhoto = livePhoto else { return Self.finish(continuation, info) }
            guard !Self.isPreview(info) else { return }
            continuation.yield(.content(.livePhoto(livePhoto)))
            continuation.finish()
        }
    }

    private func requestVideo(of asset: PHAsset, _ continuation: Continuation) -> PHImageRequestID {
        let options = PHVideoRequestOptions()
        options.isNetworkAccessAllowed = true
        options.progressHandler = { @Sendable fraction, _, _, _ in continuation.yield(.progress(fraction)) }
        requestPreview(of: asset, continuation)
        return manager.requestPlayerItem(forVideo: asset, options: options) { @Sendable playerItem, info in
            guard let playerItem = playerItem else { return Self.finish(continuation, info) }
            continuation.yield(.content(.video(playerItem)))
            continuation.finish()
        }
    }

    /// Something to look at while a Live Photo or video loads. It never waits for the network.
    private func requestPreview(of asset: PHAsset, _ continuation: Continuation) {
        let options = PHImageRequestOptions()
        options.deliveryMode = .fastFormat
        manager.requestImage(for: asset,
                             targetSize: CGSize(width: 800, height: 800),
                             contentMode: .aspectFit,
                             options: options) { @Sendable image, _ in
            if let image = image { continuation.yield(.preview(image)) }
        }
    }

    // MARK: - Helpers
    private static func thumbnailOptions() -> PHImageRequestOptions {
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true
        return options
    }

    private static func viewerOptions(progress: (@Sendable (Double) -> Void)?) -> PHImageRequestOptions {
        let options = PHImageRequestOptions()
        options.deliveryMode = .opportunistic
        options.isNetworkAccessAllowed = true
        options.progressHandler = { @Sendable fraction, _, _, _ in progress?(fraction) }
        return options
    }

    private static func viewerSize(of asset: PHAsset) -> CGSize {
        let longSide = max(asset.pixelWidth, asset.pixelHeight, 1)
        let scale = min(1, CGFloat(Constants.maximumViewerSide) / CGFloat(longSide))
        return CGSize(width: CGFloat(asset.pixelWidth) * scale, height: CGFloat(asset.pixelHeight) * scale)
    }

    nonisolated private static func isPreview(_ info: [AnyHashable: Any]?) -> Bool {
        info?[PHImageResultIsDegradedKey] as? Bool == true
    }

    /// Ends a request that brought nothing: because it was cancelled, or because of an error.
    nonisolated private static func finish(_ continuation: Continuation, _ info: [AnyHashable: Any]?) {
        if info?[PHImageCancelledKey] as? Bool == true {
            continuation.finish(throwing: CancellationError())
            return
        }
        let isInCloud = info?[PHImageResultIsInCloudKey] as? Bool == true
        continuation.finish(throwing: translate(info?[PHImageErrorKey] as? Error, isInCloud: isInCloud))
    }

    nonisolated static func translate(_ error: Error?, isInCloud: Bool) -> Error {
        switch (error as? PHPhotosError)?.code {
        case .userCancelled:
            return CancellationError()
        case .networkError, .networkAccessRequired:
            return LibraryError.cloudUnavailable
        default:
            let isNetworkError = (error as NSError?)?.domain == NSURLErrorDomain
            return isInCloud || isNetworkError ? LibraryError.cloudUnavailable : LibraryError.photoUnavailable
        }
    }

    /// The system usually answers on the main thread, but does not promise it for every request.
    nonisolated private static func onMain(_ work: @escaping @MainActor @Sendable () -> Void) {
        if Thread.isMainThread {
            MainActor.assumeIsolated(work)
        } else {
            DispatchQueue.main.async(execute: work)
        }
    }
}
