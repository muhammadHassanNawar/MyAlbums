//
//  AlbumsViewController+Editing.swift
//  MyAlbums
//

import UIKit

// MARK: - Menus
extension AlbumsViewController {
    func setupMenus() {
        let addButton = UIBarButtonItem(systemItem: .add, primaryAction: UIAction { [weak self] _ in
            self?.askForNewAlbum()
        })
        addButton.accessibilityLabel = String(localized: "New Album")
        addButton.accessibilityIdentifier = "NewAlbumButton"

        let moreButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis.circle"), menu: makeLibraryMenu())
        moreButton.accessibilityLabel = String(localized: "More")
        moreButton.accessibilityIdentifier = "MoreButton"
        navigationItem.rightBarButtonItems = [moreButton, addButton]
    }

    private func makeLibraryMenu() -> UIMenu {
        let sources = UIMenu(options: [.displayInline, .singleSelection], children: [
            UIAction(title: String(localized: "My Photos"),
                     image: UIImage(systemName: "photo.on.rectangle"),
                     state: viewModel.source == .photos ? .on : .off) { [viewModel] _ in viewModel.use(.photos) },
            UIAction(title: String(localized: "Demo Albums"),
                     image: UIImage(systemName: "sparkles"),
                     state: viewModel.source == .demo ? .on : .off) { [viewModel] _ in viewModel.use(.demo) }
        ])
        let privacy = UIAction(title: String(localized: "Privacy"),
                               image: UIImage(systemName: "hand.raised")) { [viewModel] _ in viewModel.showPrivacy() }
        return UIMenu(children: [sources, privacy])
    }
}

// MARK: - Editing
extension AlbumsViewController {
    func askForNewAlbum() {
        askForAlbumName(title: String(localized: "New Album"),
                        actionTitle: String(localized: "Create")) { [viewModel] name in
            viewModel.createAlbum(title: name)
        }
    }

    private func askForNewName(of album: Album) {
        askForAlbumName(title: String(localized: "Rename Album"),
                        text: album.title,
                        actionTitle: String(localized: "Save")) { [viewModel] name in
            viewModel.rename(album, to: name)
        }
    }

    private func confirmDeletion(of album: Album) {
        let alert = UIAlertController(
            title: String(localized: "Delete “\(album.title)”?"),
            message: String(localized: "Only the album is deleted. Its photos stay in your library."),
            preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: String(localized: "Delete Album"), style: .destructive) { [viewModel] _ in
            viewModel.delete(album)
        })
        present(alert, animated: true)
    }

    private func actions(for album: Album) -> [UIAction] {
        var actions: [UIAction] = []
        if album.capabilities.contains(.rename) {
            actions.append(UIAction(title: String(localized: "Rename"),
                                    image: UIImage(systemName: "pencil")) { [weak self] _ in
                self?.askForNewName(of: album)
            })
        }
        if album.capabilities.contains(.delete) {
            actions.append(UIAction(title: String(localized: "Delete Album"),
                                    image: UIImage(systemName: "trash"),
                                    attributes: .destructive) { [weak self] _ in
                self?.confirmDeletion(of: album)
            })
        }
        return actions
    }

    func tableView(_ tableView: UITableView,
                   contextMenuConfigurationForRowAt indexPath: IndexPath,
                   point: CGPoint) -> UIContextMenuConfiguration? {
        guard let album = album(at: indexPath) else { return nil }
        let actions = actions(for: album)
        guard !actions.isEmpty else { return nil }
        return UIContextMenuConfiguration(actionProvider: { _ in UIMenu(children: actions) })
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        guard let album = album(at: indexPath) else { return nil }
        var actions: [UIContextualAction] = []
        if album.capabilities.contains(.delete) {
            let title = String(localized: "Delete Album")
            actions.append(UIContextualAction(style: .destructive, title: title) { [weak self] _, _, completion in
                self?.confirmDeletion(of: album)
                // The row only disappears when the library reports the change.
                completion(false)
            })
        }
        if album.capabilities.contains(.rename) {
            let title = String(localized: "Rename")
            actions.append(UIContextualAction(style: .normal, title: title) { [weak self] _, _, completion in
                self?.askForNewName(of: album)
                completion(true)
            })
        }
        return UISwipeActionsConfiguration(actions: actions)
    }

    func album(at indexPath: IndexPath) -> Album? {
        guard Section(rawValue: indexPath.section) == .albums,
              indexPath.row < viewModel.numberOfAlbums else { return nil }
        return viewModel.album(at: indexPath.row)
    }
}

// MARK: - Dropping photos on an album
extension AlbumsViewController: UITableViewDropDelegate {
    func tableView(_ tableView: UITableView, canHandle session: UIDropSession) -> Bool {
        // Only photos dragged inside the app: files from elsewhere would have to be copied into the library.
        session.localDragSession != nil
    }

    func tableView(_ tableView: UITableView,
                   dropSessionDidUpdate session: UIDropSession,
                   withDestinationIndexPath destinationIndexPath: IndexPath?) -> UITableViewDropProposal {
        guard let album = destinationIndexPath.flatMap(album), album.capabilities.contains(.addItems) else {
            return UITableViewDropProposal(operation: .forbidden)
        }
        return UITableViewDropProposal(operation: .copy, intent: .insertIntoDestinationIndexPath)
    }

    func tableView(_ tableView: UITableView, performDropWith coordinator: UITableViewDropCoordinator) {
        guard let album = coordinator.destinationIndexPath.flatMap(album) else { return }
        let items = coordinator.items.compactMap { $0.dragItem.localObject as? MediaItem }
        guard !items.isEmpty else { return }
        viewModel.add(items, to: album)
    }
}
