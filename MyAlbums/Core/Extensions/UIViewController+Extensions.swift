//
//  UIViewController+Extensions.swift
//  MyAlbums
//

import UIKit

extension UIViewController {
    /// Asks for the name of an album. The confirm button is disabled while the name is empty.
    func askForAlbumName(title: String,
                         text: String = "",
                         actionTitle: String,
                         completion: @escaping (String) -> Void) {
        let alert = UIAlertController(title: title, message: nil, preferredStyle: .alert)
        let confirm = UIAlertAction(title: actionTitle, style: .default) { [weak alert] _ in
            completion(alert?.textFields?.first?.text ?? "")
        }
        confirm.isEnabled = !text.isEmpty
        alert.addTextField { [weak confirm] field in
            field.text = text
            field.placeholder = String(localized: "Album name")
            field.accessibilityIdentifier = "AlbumNameField"
            field.autocapitalizationType = .words
            field.addAction(UIAction { [weak field, weak confirm] _ in
                let name = field?.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                confirm?.isEnabled = !name.isEmpty
            }, for: .editingChanged)
        }
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        alert.addAction(confirm)
        alert.preferredAction = confirm
        present(alert, animated: true)
    }

    /// Reports a problem that belongs to something the user just did.
    func showAlert(for message: ErrorMessage) {
        let alert = UIAlertController(title: message.title,
                                      message: message.explanation + "\n" + message.suggestion,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "OK"), style: .default))
        topPresenter.present(alert, animated: true)
    }

    /// The screen that is on top of this one, so that a message is never lost behind it.
    private var topPresenter: UIViewController {
        var top: UIViewController = self
        while let presented = top.presentedViewController, !presented.isBeingDismissed { top = presented }
        return top
    }
}
