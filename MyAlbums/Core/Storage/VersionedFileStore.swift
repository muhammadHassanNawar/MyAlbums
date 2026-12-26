//
//  VersionedFileStore.swift
//  MyAlbums
//

import Foundation

/// Saves one value as a JSON file that knows its format version.
///
/// Old files are upgraded one version at a time. A damaged file is deleted, so that it can
/// never stop the app: everything stored this way can be loaded again.
struct VersionedFileStore<Value: Codable & Sendable>: Sendable {
    /// Turns the JSON object of one version into the next version's.
    typealias Migration = @Sendable ([String: Any]) throws -> [String: Any]

    enum StoreError: Error, Equatable {
        case tooLarge
        case unknownVersion(Int)
        case damaged
    }

    private struct Envelope: Codable {
        let version: Int
        let value: Value
    }

    let url: URL
    let version: Int
    /// The largest file that may be written, in bytes.
    let sizeLimit: Int
    /// Upgrades, by the version they start from.
    let migrations: [Int: Migration]

    func save(_ value: Value) throws {
        let data = try JSONEncoder().encode(Envelope(version: version, value: value))
        guard data.count <= sizeLimit else { throw StoreError.tooLarge }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }

    /// - Returns: Nil when nothing is saved, or when the file was damaged and has been removed.
    func load() -> Value? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        do {
            return try decode(data)
        } catch {
            remove()
            return nil
        }
    }

    func remove() {
        try? FileManager.default.removeItem(at: url)
    }

    func decode(_ data: Data) throws -> Value {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              var fileVersion = object["version"] as? Int,
              var value = object["value"] as? [String: Any] else { throw StoreError.damaged }
        while fileVersion < version {
            guard let migrate = migrations[fileVersion] else { throw StoreError.unknownVersion(fileVersion) }
            value = try migrate(value)
            fileVersion += 1
        }
        // A file written by a newer version of the app cannot be read safely.
        guard fileVersion == version else { throw StoreError.unknownVersion(fileVersion) }
        let upgraded = try JSONSerialization.data(withJSONObject: ["version": version, "value": value])
        return try JSONDecoder().decode(Envelope.self, from: upgraded).value
    }
}
