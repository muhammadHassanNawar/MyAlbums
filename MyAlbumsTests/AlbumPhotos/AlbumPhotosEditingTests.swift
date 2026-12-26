//
//  AlbumPhotosEditingTests.swift
//  MyAlbumsTests
//

import Combine
import Foundation
import Testing
@testable import MyAlbums

extension UnitTests {
    @MainActor
    final class AlbumPhotosEditingTests {
        private let wireFrame = AlbumPhotosWireFrameMock()
        private let library = DemoAlbumLibrary.fixture()
        private var changes: [UndoableChange] = []
        private var cancellables = Set<AnyCancellable>()

        @Test func removedItemsComeBackInTheSamePlaces() async throws {
            let viewModel = try await makeLoaded(albumAt: 0)
            viewModel.removeItems(at: [0, 2])
            try await waitUntil { self.ids(of: viewModel) == ["12"] && !self.changes.isEmpty }
            #expect(changes[0].message == "2 items removed")
            viewModel.undo(changes[0])
            try await waitUntil { self.ids(of: viewModel) == ["11", "12", "13"] }
        }

        @Test func lastItemCanBeRemovedAndUndone() async throws {
            let viewModel = try await makeLoaded(albumAt: 0)
            viewModel.removeItems(at: [0, 1, 2])
            try await waitUntil { viewModel.numberOfItems == 0 && !self.changes.isEmpty }
            #expect(viewModel.emptyMessage == "This album is empty.")
            viewModel.undo(changes[0])
            try await waitUntil { self.ids(of: viewModel) == ["11", "12", "13"] }
        }

        @Test func itemCanBeMovedAndUndone() async throws {
            let viewModel = try await makeLoaded(albumAt: 0)
            viewModel.moveItem(at: 0, to: 2)
            try await waitUntil { self.ids(of: viewModel) == ["12", "13", "11"] && !self.changes.isEmpty }
            viewModel.undo(changes[0])
            try await waitUntil { self.ids(of: viewModel) == ["11", "12", "13"] }
        }

        @Test func searchResultsCannotBeReordered() async throws {
            let viewModel = try await makeLoaded(albumAt: 0)
            #expect(viewModel.canReorder)
            viewModel.search(for: "sunset")
            #expect(!viewModel.canReorder)
        }

        @Test func pickedPhotosAreAdded() async throws {
            let viewModel = try await makeLoaded(albumAt: 1)
            wireFrame.itemsToPick = [try await library.loadAllItems().item(at: 1)]
            viewModel.addPhotos()
            try await waitUntil { self.ids(of: viewModel) == ["12"] }
        }

        @Test func pickerReturnsTheChosenItems() async throws {
            let album = try await library.loadAlbums(isRefresh: false).albums[1]
            let viewModel = AlbumPhotosViewModel(content: .everything(addingTo: album),
                                                 interactor: AlbumPhotosInteractor(library: library),
                                                 wireFrame: wireFrame)
            viewModel.load()
            try await waitUntil { viewModel.numberOfItems == 3 }
            #expect(viewModel.isPicker)
            #expect(viewModel.capabilities.isEmpty)
            viewModel.finishPicking(at: [0, 2, 99])
            #expect(wireFrame.pickedItems??.map(\.id) == ["11", "13"])
        }

        @Test func titleFollowsTheAlbum() async throws {
            let viewModel = try await makeLoaded(albumAt: 0)
            try await library.renameAlbum(withID: "1", to: "Summer")
            #expect(viewModel.titlePublisher.latest == "Summer")
        }

        private func ids(of viewModel: AlbumPhotosViewModel) -> [String] {
            (0..<viewModel.numberOfItems).map { viewModel.item(at: $0).id }
        }

        private func makeLoaded(albumAt index: Int) async throws -> AlbumPhotosViewModel {
            let album = try await library.loadAlbums(isRefresh: false).albums[index]
            let viewModel = AlbumPhotosViewModel(content: .album(album),
                                                 interactor: AlbumPhotosInteractor(library: library),
                                                 wireFrame: wireFrame)
            viewModel.undoPublisher.sink { [weak self] in self?.changes.append($0) }.store(in: &cancellables)
            // The grid applies batch updates. Without a grid, the test does.
            viewModel.updatePublisher.sink { update in
                if case .batch(_, let apply) = update { apply() }
            }.store(in: &cancellables)
            viewModel.load()
            try await waitUntil { viewModel.statePublisher.latest == .loaded }
            return viewModel
        }
    }
}
