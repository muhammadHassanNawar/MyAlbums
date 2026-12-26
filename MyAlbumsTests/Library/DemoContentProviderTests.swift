//
//  DemoContentProviderTests.swift
//  MyAlbumsTests
//

import Foundation
import Testing
@testable import MyAlbums

extension UnitTests {
    struct DemoContentProviderTests {
        private let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        private var store: VersionedFileStore<DemoContent> { DemoContent.store(in: directory) }

        @Test func downloadIsSavedAndReused() async throws {
            let network = NetworkServiceMock()
            let provider = DemoContentProvider(networkService: network, store: store)

            let first = try await provider.loadContent(isRefresh: false)
            let second = try await provider.loadContent(isRefresh: false)

            #expect(first.content.albums.map(\.photos.count) == [2, 1])
            #expect(first.content == second.content)
            #expect(network.requestCount == 3, "The second load must use the saved copy")
        }

        @Test func oldCopyIsRefreshed() async throws {
            try store.save(.fixture(savedAt: Date(timeIntervalSinceNow: -2 * DemoContentProvider.maximumAge)))
            let network = NetworkServiceMock()
            let result = try await DemoContentProvider(networkService: network, store: store)
                .loadContent(isRefresh: false)
            #expect(network.requestCount == 3)
            #expect(result.isOfflineCopy == false)
        }

        @Test func offlineCopyIsUsedWhenDownloadFails() async throws {
            try store.save(.fixture())
            let network = NetworkServiceMock()
            network.error = NetworkError.offline
            let result = try await DemoContentProvider(networkService: network, store: store)
                .loadContent(isRefresh: true)
            #expect(result.isOfflineCopy)
            #expect(result.content == .fixture())
        }

        @Test func errorIsReportedWithoutCopy() async throws {
            let network = NetworkServiceMock()
            network.error = NetworkError.offline
            await #expect(throws: NetworkError.offline) {
                try await DemoContentProvider(networkService: network, store: store).loadContent(isRefresh: false)
            }
        }
    }

    struct VersionedFileStoreTests {
        private let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        private var store: VersionedFileStore<DemoContent> { DemoContent.store(in: directory) }

        @Test func valueSurvivesSaving() throws {
            #expect(store.load() == nil)
            try store.save(.fixture())
            #expect(store.load() == .fixture())
        }

        @Test func versionOneIsUpgraded() throws {
            try write("""
            {"version": 1, "value": {"owner": {"name": "A", "address": "B"},
             "albums": [{"id": 1, "title": "Old", "photos": []}]}}
            """)
            let content = try #require(store.load())
            #expect(content.albums.map(\.title) == ["Old"])
            #expect(content.savedAt == .distantPast)
        }

        @Test(arguments: ["not json", "{}", "{\"version\": 2, \"value\": {}}", "{\"version\": 99, \"value\": {}}"])
        func damagedOrUnknownFileIsRemoved(_ text: String) throws {
            try write(text)
            #expect(store.load() == nil)
            #expect(!FileManager.default.fileExists(atPath: store.url.path))
        }

        @Test func sizeIsLimited() {
            let small = VersionedFileStore<DemoContent>(url: store.url, version: 2, sizeLimit: 10, migrations: [:])
            #expect(throws: VersionedFileStore<DemoContent>.StoreError.tooLarge) { try small.save(.fixture()) }
        }

        private func write(_ text: String) throws {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try Data(text.utf8).write(to: store.url)
        }
    }

    struct DemoImageAddressTests {
        @Test func sizeFollowsCellAndScreen() throws {
            let url = try #require(URL(string: "https://picsum.photos/seed/1/600"))
            #expect(DemoImageAddress.url(url, fittingPixels: 130 * 3).lastPathComponent == "400")
            #expect(DemoImageAddress.url(url, fittingPixels: 124 * 2).lastPathComponent == "300")
        }

        @Test func unknownAddressIsLeftAlone() throws {
            let url = try #require(URL(string: "https://example.com/photo.jpg"))
            #expect(DemoImageAddress.url(url, fittingPixels: 300) == url)
        }
    }
}

/// Answers with one user, two albums and three photos.
final class NetworkServiceMock: NetworkServiceProtocol, @unchecked Sendable {
    var error: Error?
    private let lock = NSLock()
    private var count = 0
    var requestCount: Int { lock.withLock { count } }

    func request<Model: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Model {
        lock.withLock { count += 1 }
        if let error = error { throw error }
        return try JSONDecoder().decode(Model.self, from: Data(json(for: endpoint.path).utf8))
    }

    private func json(for path: String) -> String {
        switch path {
        case "/albums":
            return #"[{"id": 1, "title": "One"}, {"id": 2, "title": "Two"}]"#
        case "/photos":
            return """
            [{"albumId": 1, "id": 1, "title": "a", "url": "https://example.com/1"},
             {"albumId": 1, "id": 2, "title": "b", "url": "https://example.com/2"},
             {"albumId": 2, "id": 3, "title": "c", "url": "https://example.com/3"}]
            """
        default:
            return #"{"id": 1, "name": "A", "address": {"city": "Cairo"}}"#
        }
    }
}
