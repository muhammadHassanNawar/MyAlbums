//
//  AlbumPhotosViewController+Editing.swift
//  MyAlbums
//

import UIKit

// MARK: - Buttons
extension AlbumPhotosViewController {
    func updateButtons() {
        if viewModel.isPicker {
            showPickerButtons()
        } else if isSelecting {
            showSelectionButtons()
        } else {
            showAlbumButtons()
        }
    }

    func setSelecting(_ isSelecting: Bool) {
        self.isSelecting = isSelecting
        collectionView.allowsMultipleSelection = isSelecting
        navigationController?.setToolbarHidden(!isSelecting, animated: true)
        updateButtons()
    }

    private func showAlbumButtons() {
        var buttons: [UIBarButtonItem] = []
        if viewModel.capabilities.contains(.addItems) {
            let add = UIAction { [viewModel] _ in viewModel.addPhotos() }
            let addButton = UIBarButtonItem(systemItem: .add, primaryAction: add)
            addButton.accessibilityLabel = String(localized: "Add Photos")
            addButton.accessibilityIdentifier = "AddPhotosButton"
            buttons.append(addButton)
        }
        if viewModel.capabilities.contains(.removeItems), viewModel.hasItems {
            let select = UIAction(title: String(localized: "Select")) { [weak self] _ in self?.setSelecting(true) }
            let selectButton = UIBarButtonItem(primaryAction: select)
            selectButton.accessibilityIdentifier = "SelectButton"
            buttons.append(selectButton)
        }
        navigationItem.rightBarButtonItems = buttons
    }

    private func showPickerButtons() {
        let cancel = UIAction { [viewModel] _ in viewModel.finishPicking(at: nil) }
        navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .cancel, primaryAction: cancel)
        let done = UIAction { [weak self] _ in
            guard let self = self else { return }
            self.viewModel.finishPicking(at: self.selectedIndexes)
        }
        let doneButton = UIBarButtonItem(systemItem: .done, primaryAction: done)
        doneButton.isEnabled = !selectedIndexes.isEmpty
        doneButton.accessibilityIdentifier = "PickerDoneButton"
        navigationItem.rightBarButtonItem = doneButton
    }

    private func showSelectionButtons() {
        let cancel = UIAction { [weak self] _ in self?.setSelecting(false) }
        navigationItem.rightBarButtonItems = [UIBarButtonItem(systemItem: .cancel, primaryAction: cancel)]

        let title = selectedIndexes.isEmpty
            ? String(localized: "Remove from Album")
            : String(localized: "Remove \(selectedIndexes.count) items from Album")
        let removeButton = UIBarButtonItem(primaryAction: UIAction(title: title) { [weak self] _ in
            self?.confirmRemoval()
        })
        removeButton.isEnabled = !selectedIndexes.isEmpty
        removeButton.accessibilityIdentifier = "RemoveButton"
        toolbarItems = [.flexibleSpace(), removeButton, .flexibleSpace()]
    }

    private var selectedIndexes: [Int] {
        (collectionView.indexPathsForSelectedItems ?? []).map(\.item).sorted()
    }

    /// Says clearly that the photos are not deleted.
    private func confirmRemoval() {
        let indexes = selectedIndexes
        let alert = UIAlertController(
            title: String(localized: "Remove \(indexes.count) items from this album?"),
            message: String(localized: """
            They stay in your library and in other albums. To delete a photo everywhere, use the Photos app.
            """),
            preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: String(localized: "Remove"), style: .destructive) { [weak self] _ in
            self?.setSelecting(false)
            self?.viewModel.removeItems(at: indexes)
        })
        present(alert, animated: true)
    }
}

// MARK: - Moving photos
extension AlbumPhotosViewController: UICollectionViewDragDelegate, UICollectionViewDropDelegate {
    func collectionView(_ collectionView: UICollectionView,
                        itemsForBeginning session: UIDragSession,
                        at indexPath: IndexPath) -> [UIDragItem] {
        let selected = selectedIndexes
        // Dragging one of the selected photos takes all of them along.
        let indexes = isSelecting && selected.contains(indexPath.item) ? selected : [indexPath.item]
        return indexes.filter { $0 < viewModel.numberOfItems }.map { index in
            // The provider is empty, so other apps cannot receive the photo.
            let dragItem = UIDragItem(itemProvider: NSItemProvider())
            dragItem.localObject = viewModel.item(at: index)
            return dragItem
        }
    }

    func collectionView(_ collectionView: UICollectionView,
                        dragSessionIsRestrictedToDraggingApplication session: UIDragSession) -> Bool {
        true
    }

    func collectionView(_ collectionView: UICollectionView,
                        dropSessionDidUpdate session: UIDropSession,
                        withDestinationIndexPath destinationIndexPath: IndexPath?) -> UICollectionViewDropProposal {
        guard collectionView.hasActiveDrag, viewModel.canReorder, session.items.count == 1 else {
            return UICollectionViewDropProposal(operation: .forbidden)
        }
        return UICollectionViewDropProposal(operation: .move, intent: .insertAtDestinationIndexPath)
    }

    func collectionView(_ collectionView: UICollectionView,
                        performDropWith coordinator: UICollectionViewDropCoordinator) {
        guard let source = coordinator.items.first?.sourceIndexPath,
              let destination = coordinator.destinationIndexPath else { return }
        viewModel.moveItem(at: source.item, to: min(destination.item, viewModel.numberOfItems - 1))
    }

    /// Dragging is hard with VoiceOver, so moving is also offered as an action.
    func moveActions(for cell: UICollectionViewCell) -> [UIAccessibilityCustomAction]? {
        guard viewModel.canReorder else { return nil }
        let moves = [(String(localized: "Move Earlier"), -1), (String(localized: "Move Later"), 1)]
        return moves.map { name, offset in
            UIAccessibilityCustomAction(name: name) { [weak self, weak cell] _ in
                guard let self = self, let index = cell.flatMap(self.collectionView.indexPath)?.item,
                      (0..<self.viewModel.numberOfItems).contains(index + offset) else { return false }
                self.viewModel.moveItem(at: index, to: index + offset)
                return true
            }
        }
    }
}
