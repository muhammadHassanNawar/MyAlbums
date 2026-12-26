//
//  Diagnostics.swift
//  MyAlbums
//

import Foundation
import os

/// Writes problems to the system log.
///
/// The log never contains anything about the user's library: no album names, no photos and no
/// identifiers. `StaticString` makes sure of it, because it only accepts text from the source code.
enum Diagnostics {
    private static let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "MyAlbums", category: "App")

    static func log(_ error: Error, while activity: StaticString) {
        let error = error as NSError
        logger.error("""
        Failed while \(String(describing: activity), privacy: .public): \
        \(error.domain, privacy: .public) \(error.code, privacy: .public)
        """)
    }

    static func log(_ event: StaticString, count: Int) {
        logger.notice("\(String(describing: event), privacy: .public): \(count, privacy: .public)")
    }
}
