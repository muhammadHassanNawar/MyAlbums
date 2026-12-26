//
//  Photo.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import CoreGraphics
import Foundation

struct Photo: Decodable, Equatable, Sendable {
    let title: String
    let url: URL
    let thumbnailUrl: URL

    /// The address of a square version that is just large enough for `pixels`.
    ///
    /// The image server takes the size as the last part of the address. Sizes are rounded up to a
    /// multiple of 100, so that almost equal cells share one cached file.
    func imageURL(fittingPixels pixels: CGFloat) -> URL {
        guard Int(url.lastPathComponent) != nil else { return url }
        let size = max(Int((pixels / 100).rounded(.up)) * 100, 100)
        return url.deletingLastPathComponent().appendingPathComponent(String(size))
    }
}
