//
//  AlbumsEditingTests.swift
//  MyAlbumsTests
//

import Combine
import Foundation
import Testing
@testable import MyAlbums

extension UnitTests {
    @MainActor
    final class AlbumsEditingTests {
        private let wireFrame = AlbumsWireFrameMock()
        private let library = DemoAlbumLibrary.fixture()
        private let viewModel: AlbumsViewModel
        private var changes: [UndoableChange] = []
        private var errors: [ErrorMessage] = []
        private var cancellables = Set<AnyCancellable>()

        init() {
            viewModel = AlbumsViewModel(source: .photos,
                                        interactor: AlbumsInteractor(library: library),
                                        wireFrame: wireFrame)
            viewModel.undoPublisher.sink { [weak self] in self?.changes.append($0) }.store(in: &cancellables)
            viewModel.editErrorPublisher.sink { [weak self] in self?.errors.append($0) }.store(in: &cancellables)
        }

        @Test func albumCanBeCreated() async throws {
            try await load()
            viewModel.createAlbum(title: "  Family ")
            try await waitUntil { self.viewModel.numberOfAlbums == 3 }
            #expect(viewModel.album(at: 0).title == "Family")
        }

        @Test func emptyNameIsRefused() async throws {
            try await load()
            viewModel.createAlbum(title: "   ")
            try await waitUntil { !self.errors.isEmpty }
            #expect(errors == [ErrorMessage(LibraryError.emptyTitle)])
            #expect(viewModel.numberOfAlbums == 2)
        }

        @Test func albumCanBeRenamedAndUndone() async throws {
            try await load()
            viewModel.rename(viewModel.album(at: 0), to: "Summer")
            try await waitUntil { self.viewModel.album(at: 0).title == "Summer" && !self.changes.isEmpty }
            viewModel.undo(changes[0])
            try await waitUntil { self.viewModel.album(at: 0).title == "Holiday" }
        }

        @Test func deletedAlbumDisappears() async throws {
            try await load()
            viewModel.delete(viewModel.album(at: 0))
            try await waitUntil { self.viewModel.numberOfAlbums == 1 }
            #expect(viewModel.album(at: 0).title == "Empty")
        }

        @Test func droppedPhotosAreAddedOnceAndCanBeUndone() async throws {
            try await load()
            let items = try await library.loadItems(inAlbumWithID: "1")
            let empty = viewModel.album(at: 1)

            viewModel.add([items.item(at: 0), items.item(at: 1)], to: empty)
            try await waitUntil { self.viewModel.album(at: 1).itemCount == 2 && !self.changes.isEmpty }
            #expect(changes[0].message == "2 items added")

            viewModel.add([items.item(at: 0)], to: empty)
            try await waitUntil { !self.errors.isEmpty }
            #expect(errors == [ErrorMessage(LibraryError.alreadyInAlbum)])

            viewModel.undo(changes[0])
            try await waitUntil { self.viewModel.album(at: 1).itemCount == 0 }
        }

        @Test func editingADeletedAlbumIsExplained() async throws {
            try await load()
            let album = viewModel.album(at: 0)
            try await library.deleteAlbum(withID: album.id)
            viewModel.rename(album, to: "Late")
            try await waitUntil { !self.errors.isEmpty }
            #expect(errors == [ErrorMessage(LibraryError.albumNotFound)])
        }

        private func load() async throws {
            viewModel.load(isRefresh: false)
            try await waitUntil { self.viewModel.statePublisher.latest == .loaded }
        }
    }
}
