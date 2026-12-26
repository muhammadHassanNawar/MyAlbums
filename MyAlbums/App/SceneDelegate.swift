//
//  SceneDelegate.swift
//  MyAlbums
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var rootWireFrame: RootWireFrame?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        let rootWireFrame = RootWireFrame(window: window, services: .make())
        rootWireFrame.start()
        self.window = window
        self.rootWireFrame = rootWireFrame
    }
}
