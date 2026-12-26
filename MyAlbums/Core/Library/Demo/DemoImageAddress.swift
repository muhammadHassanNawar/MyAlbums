//
//  DemoImageAddress.swift
//  MyAlbums
//

import CoreGraphics
import Foundation

/// The demo's image server takes the size as the last part of the address.
enum DemoImageAddress {
    /// The address of a square image that is just large enough for `pixels`.
    ///
    /// Sizes are rounded up to a multiple of 100, so that almost equal cells share one cached file.
    static func url(_ url: URL, fittingPixels pixels: CGFloat) -> URL {
        guard Int(url.lastPathComponent) != nil else { return url }
        let size = max(Int((pixels / 100).rounded(.up)) * 100, 100)
        return url.deletingLastPathComponent().appendingPathComponent(String(size))
    }
}
