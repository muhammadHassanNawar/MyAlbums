//
//  TemporaryFiles.swift
//  MyAlbums
//

import Foundation

/// Files that only live while something is being shared.
enum TemporaryFiles {
    private static var directory: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("Shared", isDirectory: true)
    }

    /// Removes what earlier shares left behind and returns the address for a new file.
    static func makeURL(fileName: String) throws -> URL {
        try? FileManager.default.removeItem(at: directory)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let safeName = fileName.replacingOccurrences(of: "/", with: "-")
        return directory.appendingPathComponent(safeName)
    }
}
