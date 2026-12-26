//
//  TestWindow.swift
//  MyAlbumsTests
//

import Testing
import UIKit

/// Puts a view controller on screen for as long as the value lives.
@MainActor
final class TestWindow {
    private let window: UIWindow

    init(showing viewController: UIViewController) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        window = UIWindow(windowScene: scene)
        window.rootViewController = viewController
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
    }

    func close() {
        window.isHidden = true
        window.rootViewController = nil
    }
}
