//
//  UIViewController+Extensions.swift
//  MyAlbums
//
//  Created by Mohamed Hassan Nawar on 27/05/2022.
//

import UIKit

extension UIViewController {
    /// Shows an error with a way to try again, unless another screen is already presented.
    func showErrorAlert(message: String, onRetry: @escaping () -> Void) {
        guard presentedViewController == nil else { return }
        let alert = UIAlertController(title: String(localized: "Something went wrong"),
                                      message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: String(localized: "Retry"), style: .default) { _ in onRetry() })
        present(alert, animated: true)
    }
}
