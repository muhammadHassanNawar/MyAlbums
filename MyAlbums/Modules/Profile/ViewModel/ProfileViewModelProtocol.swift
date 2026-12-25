//
//  ProfileViewModelProtocol.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Combine

@MainActor
protocol ProfileViewModelProtocol: AnyObject {
    var title: String { get }
    var statePublisher: AnyPublisher<ViewState, Never> { get }
    var userInfo: UserInfo? { get }
    var numberOfAlbums: Int { get }

    func load()
    func albumTitle(at index: Int) -> String
    func didSelectAlbum(at index: Int)
}

/// The user details, formatted for display.
struct UserInfo: Equatable {
    let name: String
    let address: String
}
