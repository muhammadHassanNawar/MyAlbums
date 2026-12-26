//
//  WelcomeViewController.swift
//  MyAlbums
//

import UIKit

final class WelcomeViewController: UIViewController {
    private let viewModel: WelcomeViewModel

    init(viewModel: WelcomeViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func loadView() {
        view = StateView(content: StateView.Content(
            symbolName: "photo.on.rectangle.angled",
            title: String(localized: "Your albums in one place"),
            message: [
                String(localized: "My Albums needs access to your photo library to show and organize your albums."),
                String(localized: "Your photos never leave this device. The app does not upload them anywhere."),
                String(localized: "You can share all your photos, only some of them, or try the demo first.")
            ].joined(separator: "\n\n"),
            primaryAction: StateView.Action(title: String(localized: "Use My Photos")) { [viewModel] in
                Task { await viewModel.choosePhotos() }
            },
            secondaryAction: StateView.Action(title: String(localized: "Explore the Demo")) { [viewModel] in
                viewModel.chooseDemo()
            }))
        view.accessibilityIdentifier = "WelcomeView"
    }
}
