//
//  ProfileModule.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

/// Builds the profile screen and connects its layers.
@MainActor
enum ProfileModule {
    /// The API serves users with ids from 1 to 10.
    private static let availableUserIDs = 1...10

    static func build(services: AppServices) -> UIViewController {
        let wireFrame = ProfileWireFrame(services: services)
        let viewModel = ProfileViewModel(userID: Int.random(in: availableUserIDs),
                                         interactor: ProfileInteractor(networkService: services.networkService),
                                         wireFrame: wireFrame)
        let viewController = ProfileViewController(viewModel: viewModel)
        wireFrame.viewController = viewController
        return viewController
    }
}
