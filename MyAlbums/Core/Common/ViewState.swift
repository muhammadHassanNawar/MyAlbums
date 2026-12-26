//
//  ViewState.swift
//  MyAlbums
//

import Foundation

/// The state of a screen that loads its content.
enum ViewState: Equatable, Sendable {
    case idle
    case loading
    case loaded
    case failed(ErrorMessage)
}
