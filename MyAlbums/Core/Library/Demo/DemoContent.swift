//
//  DemoContent.swift
//  MyAlbums
//

import Foundation

/// The demo albums, in the form in which they are saved on the device.
struct DemoContent: Codable, Equatable, Sendable {
    struct Photo: Codable, Equatable, Sendable {
        let id: Int
        let title: String
        let url: URL
    }

    struct Album: Codable, Equatable, Sendable {
        let id: Int
        let title: String
        let photos: [Photo]
    }

    let owner: UserInfo?
    let albums: [Album]
    /// When the content was downloaded.
    let savedAt: Date
}

// MARK: - Storage
extension DemoContent {
    static let currentVersion = 2

    /// - Parameter directory: The caches folder in the app, and a temporary one in tests.
    static func store(in directory: URL) -> VersionedFileStore<DemoContent> {
        VersionedFileStore(url: directory.appendingPathComponent("DemoContent.json"),
                           version: currentVersion,
                           sizeLimit: 2_000_000,
                           migrations: [1: addSaveDate])
    }

    /// Version 1 had no save date. Its content counts as very old, so it is refreshed soon.
    @Sendable
    private static func addSaveDate(_ value: [String: Any]) -> [String: Any] {
        var value = value
        value["savedAt"] = Date.distantPast.timeIntervalSinceReferenceDate
        return value
    }
}
