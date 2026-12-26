//
//  PrivacyViewController.swift
//  MyAlbums
//

import UIKit

/// Explains what happens to the user's photos.
final class PrivacyViewController: UIViewController {
    override func loadView() {
        view = StateView(content: StateView.Content(
            symbolName: "hand.raised",
            title: String(localized: "Your photos stay with you"),
            message: [
                String(localized: "Your photos never leave this device. The app does not upload them anywhere."),
                String(localized: """
                Only you can send a photo somewhere, with the Share button. Photos that you keep in iCloud are \
                downloaded by the system.
                """),
                String(localized: "The demo downloads sample albums from the internet. It never uses your photos.")
            ].joined(separator: "\n\n")))
        view.accessibilityIdentifier = "PrivacyView"
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = String(localized: "Privacy")
        let close = UIAction { [weak self] _ in self?.dismiss(animated: true) }
        navigationItem.rightBarButtonItem = UIBarButtonItem(systemItem: .done, primaryAction: close)
    }
}
