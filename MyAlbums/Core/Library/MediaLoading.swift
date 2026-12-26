//
//  MediaLoading.swift
//  MyAlbums
//

import AVFoundation
import Combine
import Photos
import UIKit

/// The full-size version of an item.
enum MediaContent {
    case image(UIImage)
    case livePhoto(PHLivePhoto)
    case video(AVPlayerItem)
}

/// The steps of loading an item for the viewer.
enum MediaContentEvent {
    /// A small version that is available at once.
    case preview(UIImage)
    /// A download is running. From 0 to 1.
    case progress(Double)
    case content(MediaContent)
}

/// Loads the images and videos of a library.
@MainActor
protocol MediaLoading: AnyObject {
    /// Loads a square image. The completion may run more than once, first with a blurry version.
    /// - Parameter pixels: The side of the square on screen, in pixels.
    /// - Returns: Cancels the request when it is cancelled or released.
    func loadThumbnail(for item: MediaItem,
                       pixels: CGFloat,
                       completion: @escaping @MainActor (UIImage?) -> Void) -> AnyCancellable
    /// Loads thumbnails ahead of time, for cells that are about to appear.
    func startPreparingThumbnails(for items: [MediaItem], pixels: CGFloat)
    func stopPreparingThumbnails(for items: [MediaItem], pixels: CGFloat)

    /// Loads an item for the viewer. Ending the iteration, or cancelling its task, stops the download.
    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error>
    /// Starts loading an item that is next to the one on screen.
    func prepareContent(for item: MediaItem)
    /// Writes the original to a temporary file for the share sheet.
    func exportFile(for item: MediaItem) async throws -> URL
}
