//
//  ProfileViewModel.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import Combine
import Foundation

@MainActor
final class ProfileViewModel: ProfileViewModelProtocol {
    // MARK: - Properties
    let title = String(localized: "Profile")

    var statePublisher: AnyPublisher<ViewState, Never> { $state.eraseToAnyPublisher() }
    var numberOfAlbums: Int { albums.count }

    private(set) var userInfo: UserInfo?

    @Published private var state: ViewState = .idle
    private var albums: [Album] = []
    private var loadTask: Task<Void, Never>?

    private let userID: Int
    private let interactor: ProfileInteractorProtocol
    private let wireFrame: ProfileWireFrameProtocol

    // MARK: - Lifecycle
    init(userID: Int, interactor: ProfileInteractorProtocol, wireFrame: ProfileWireFrameProtocol) {
        self.userID = userID
        self.interactor = interactor
        self.wireFrame = wireFrame
    }

    deinit {
        loadTask?.cancel()
    }

    // MARK: - ProfileViewModelProtocol
    func load() {
        guard state != .loading else { return }
        state = .loading

        loadTask = Task { [weak self, interactor, userID] in
            do {
                async let user = interactor.loadUser(id: userID)
                async let albums = interactor.loadAlbums(userID: userID)
                let content = try await (user: user, albums: albums)
                self?.show(user: content.user, albums: content.albums)
            } catch is CancellationError {
                self?.state = .idle
            } catch {
                self?.state = .failed(ErrorMessage(error))
            }
        }
    }

    func albumTitle(at index: Int) -> String {
        albums[index].title
    }

    func didSelectAlbum(at index: Int) {
        guard albums.indices.contains(index) else { return }
        wireFrame.showPhotos(of: albums[index])
    }

    // MARK: - Private methods
    private func show(user: User, albums: [Album]) {
        userInfo = UserInfo(name: user.name, address: user.address.fullAddress)
        self.albums = albums
        state = .loaded
    }
}
