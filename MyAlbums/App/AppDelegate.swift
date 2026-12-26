//
//  AppDelegate.swift
//  MyAlbums
//

import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    private let metricsObserver = MetricsObserver()

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        metricsObserver.start()
        return true
    }
}
