//
//  PhotoTests.swift
//  MyAlbumsTests
//

import Testing
import Foundation
@testable import MyAlbums

extension UnitTests {
    struct PhotoTests {
        @Test func imageSizeFollowsCellAndScreen() throws {
            let url = try #require(URL(string: "https://picsum.photos/seed/1/600"))
            let photo = Photo(title: "A photo", url: url, thumbnailUrl: url)
            #expect(photo.imageURL(fittingPixels: 130 * 3).absoluteString == "https://picsum.photos/seed/1/400")
            #expect(photo.imageURL(fittingPixels: 124 * 2).absoluteString == "https://picsum.photos/seed/1/300")
        }

        @Test func unknownAddressIsLeftAlone() throws {
            let url = try #require(URL(string: "https://example.com/photo.jpg"))
            #expect(Photo(title: "", url: url, thumbnailUrl: url).imageURL(fittingPixels: 300) == url)
        }
    }
}
