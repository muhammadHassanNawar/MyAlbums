//
//  DemoMediaLoader.swift
//  MyAlbums
//

import Combine
@preconcurrency import SDWebImage
import UIKit

/// Downloads the demo's images and keeps them on the device for offline use.
@MainActor
final class DemoMediaLoader: MediaLoading {
    private enum Constants {
        static let viewerPixels: CGFloat = 1200
        static let previewPixels: CGFloat = 400
        static let diskLimit: UInt = 100_000_000
        static let diskAge: TimeInterval = 7 * 24 * 60 * 60
    }

    private let manager: SDWebImageManager
    private let prefetcher: SDWebImagePrefetcher
    private var prefetches: [URL: SDWebImagePrefetchToken] = [:]

    init() {
        let cache = SDImageCache(namespace: "DemoImages")
        cache.config.maxDiskSize = Constants.diskLimit
        cache.config.maxDiskAge = Constants.diskAge
        manager = SDWebImageManager(cache: cache, loader: SDWebImageDownloader.shared)
        prefetcher = SDWebImagePrefetcher(imageManager: manager)
    }

    func loadThumbnail(for item: MediaItem,
                       pixels: CGFloat,
                       completion: @escaping @MainActor (UIImage?) -> Void) -> AnyCancellable {
        guard let url = item.remoteURL else {
            completion(nil)
            return AnyCancellable {}
        }
        return load(DemoImageAddress.url(url, fittingPixels: pixels)) { result in
            completion(try? result.get())
        }
    }

    func startPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {
        for url in items.compactMap(\.remoteURL) where prefetches[url] == nil {
            prefetches[url] = prefetcher.prefetchURLs([DemoImageAddress.url(url, fittingPixels: pixels)])
        }
    }

    func stopPreparingThumbnails(for items: [MediaItem], pixels: CGFloat) {
        for url in items.compactMap(\.remoteURL) {
            prefetches.removeValue(forKey: url)?.cancel()
        }
    }

    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error> {
        AsyncThrowingStream { continuation in
            guard let url = item.remoteURL else {
                continuation.finish(throwing: NetworkError.unexpected)
                return
            }
            let preview = loadThumbnail(for: item, pixels: Constants.previewPixels) { image in
                if let image = image { continuation.yield(.preview(image)) }
            }
            let progress: @Sendable (Double) -> Void = { continuation.yield(.progress($0)) }
            let full = load(DemoImageAddress.url(url, fittingPixels: Constants.viewerPixels),
                            progress: progress) { result in
                preview.cancel()
                switch result {
                case .success(let image):
                    continuation.yield(.content(.image(image)))
                    continuation.finish()
                case .failure(let error):
                    continuation.finish(throwing: error)
                }
            }
            let requests = UncheckedSendableBox([preview, full])
            continuation.onTermination = { _ in
                Task { @MainActor in requests.value.forEach { $0.cancel() } }
            }
        }
    }

    func prepareContent(for item: MediaItem) {
        guard let url = item.remoteURL else { return }
        prefetcher.prefetchURLs([DemoImageAddress.url(url, fittingPixels: Constants.viewerPixels)])
    }

    func exportFile(for item: MediaItem) async throws -> URL {
        for try await event in content(for: item) {
            guard case .content(.image(let image)) = event else { continue }
            guard let data = image.jpegData(compressionQuality: 0.95) else { throw NetworkError.invalidResponse }
            let fileURL = try TemporaryFiles.makeURL(fileName: (item.title ?? "Photo") + ".jpg")
            try data.write(to: fileURL)
            return fileURL
        }
        throw CancellationError()
    }

    private func load(_ url: URL,
                      progress: (@Sendable (Double) -> Void)? = nil,
                      completion: @escaping @MainActor (Result<UIImage, Error>) -> Void) -> AnyCancellable {
        let report: SDImageLoaderProgressBlock = { @Sendable received, expected, _ in
            guard expected > 0 else { return }
            progress?(Double(received) / Double(expected))
        }
        // The library answers on the main queue.
        let answer: SDInternalCompletionBlock = { @Sendable image, _, error, _, _, _ in
            MainActor.assumeIsolated {
                if let image = image {
                    completion(.success(image))
                } else {
                    completion(.failure(Self.translate(error)))
                }
            }
        }
        let operation = manager.loadImage(with: url, options: .retryFailed, progress: report, completed: answer)
        return AnyCancellable { operation?.cancel() }
    }

    private static func translate(_ error: Error?) -> Error {
        guard let error = error as NSError? else { return NetworkError.unexpected }
        if error.domain == NSURLErrorDomain {
            return NetworkError.map(URLError(URLError.Code(rawValue: error.code)))
        }
        if error.domain == SDWebImageErrorDomain, error.code == SDWebImageError.cancelled.rawValue {
            return CancellationError()
        }
        let status = error.userInfo[SDWebImageErrorDownloadStatusCodeKey] as? Int
        return status.map { NetworkError.server(statusCode: $0) } ?? NetworkError.invalidResponse
    }
}
