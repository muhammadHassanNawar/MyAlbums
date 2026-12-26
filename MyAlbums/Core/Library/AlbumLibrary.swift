//
//  AlbumLibrary.swift
//  MyAlbums
//

import Combine
import UIKit

/// How much of the library the app may use.
enum LibraryAccess: Equatable, Sendable {
    case notDetermined
    case full
    /// The user shared only some photos.
    case limited
    case denied
    /// Blocked by parental controls or a device policy. The user cannot change it here.
    case restricted

    var allowsReading: Bool { self == .full || self == .limited }
}

/// The albums, and who they belong to.
struct AlbumsContent: Equatable, Sendable {
    var albums: [Album]
    /// The person the demo albums belong to. Nil for the user's own library.
    var owner: UserInfo?
    /// When the content was saved, if it is an offline copy. Nil when it is up to date.
    var offlineCopyDate: Date?
}

/// A person's details, formatted for display.
struct UserInfo: Equatable, Codable, Sendable {
    let name: String
    let address: String
}

/// A source of albums. The screens do not know whether it is the user's photo library or the demo.
@MainActor
protocol AlbumLibrary: AnyObject {
    var access: LibraryAccess { get }
    var mediaLoader: any MediaLoading { get }
    /// True when items have titles that can be searched.
    var supportsItemSearch: Bool { get }
    var changes: AnyPublisher<any LibraryChange, Never> { get }

    func requestAccess() async -> LibraryAccess
    /// Lets the user choose which photos to share, when access is limited.
    func presentLimitedAccessPicker(from viewController: UIViewController)

    /// - Parameter isRefresh: True when the user asked for the latest content.
    func loadAlbums(isRefresh: Bool) async throws -> AlbumsContent
    func loadItems(inAlbumWithID albumID: String) async throws -> any MediaList
    /// Every photo and video that can be added to an album.
    func loadAllItems() async throws -> any MediaList

    /// - Returns: The new album's identifier.
    @discardableResult
    func createAlbum(title: String) async throws -> String
    func renameAlbum(withID albumID: String, to title: String) async throws
    /// Deletes the album. Its photos stay in the library.
    func deleteAlbum(withID albumID: String) async throws
    /// - Parameter indexes: Where to put the items, in ascending order. At the end when nil.
    func addItems(withIDs itemIDs: [String], toAlbumWithID albumID: String, at indexes: IndexSet?) async throws
    /// Takes items out of the album. They stay in the library.
    func removeItems(withIDs itemIDs: [String], fromAlbumWithID albumID: String) async throws
    func moveItem(withID itemID: String, to index: Int, inAlbumWithID albumID: String) async throws
}
