//
//  Fixtures.swift
//  MyAlbumsTests
//

import Foundation
@testable import MyAlbums

extension DemoContent {
    /// Two albums: "Holiday" with three photos, and "Empty" with none.
    static func fixture(savedAt: Date = Date(timeIntervalSince1970: 1_000_000)) -> DemoContent {
        DemoContent(owner: UserInfo(name: "Leanne Graham", address: "Kulas Light, Gwenborough"),
                    albums: [
                        DemoContent.Album(id: 1, title: "Holiday", photos: [
                            .fixture(id: 11, title: "Red Sunset"),
                            .fixture(id: 12, title: "Blue lake"),
                            .fixture(id: 13, title: "sunset at sea")
                        ]),
                        DemoContent.Album(id: 2, title: "Empty", photos: [])
                    ],
                    savedAt: savedAt)
    }
}

extension DemoContent.Photo {
    static func fixture(id: Int, title: String) -> DemoContent.Photo {
        DemoContent.Photo(id: id, title: title, url: URL(fileURLWithPath: "/seed/\(id)/600"))
    }
}

@MainActor
extension DemoAlbumLibrary {
    /// A library with the fixture content and drawn images.
    static func fixture(provider: DemoContentProviderMock = DemoContentProviderMock(),
                        mediaLoader: MediaLoaderMock = MediaLoaderMock(),
                        access: LibraryAccess = .full,
                        accessAfterRequest: LibraryAccess = .full) -> DemoAlbumLibrary {
        DemoAlbumLibrary(provider: provider,
                         mediaLoader: mediaLoader,
                         access: access,
                         accessAfterRequest: accessAfterRequest)
    }
}
