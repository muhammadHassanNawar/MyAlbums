//
//  ViewState.swift
//  MyAlbums
//

import Foundation

/// The state of a screen that loads its content from the network.
enum ViewState: Equatable {
    case idle
    case loading
    case loaded
    case failed(message: String)
}
