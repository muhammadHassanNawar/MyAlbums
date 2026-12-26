//
//  GridLayout.swift
//  MyAlbums
//

import CoreGraphics

/// Works out how many square cells fit next to each other.
struct GridLayout: Equatable {
    static let spacing: CGFloat = 2
    private static let minimumColumns = 3
    private static let preferredSide: CGFloat = 130

    let columns: Int
    /// The side of a cell, in points.
    let side: CGFloat

    init(width: CGFloat) {
        columns = max(Int(width / Self.preferredSide), Self.minimumColumns)
        let available = width - Self.spacing * CGFloat(columns - 1)
        // Rounded down so that rounding never pushes the last column to the next row.
        side = max((available / CGFloat(columns)).rounded(.down), 1)
    }
}
