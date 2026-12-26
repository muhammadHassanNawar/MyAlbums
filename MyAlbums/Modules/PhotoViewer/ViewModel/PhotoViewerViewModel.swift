//
//  PhotoViewerViewModel.swift
//  MyAlbums
//

import Combine
import Foundation

@MainActor
protocol PhotoViewerViewModelProtocol: AnyObject {
    /// The item on screen. Changes when it is deleted while it is being viewed.
    var currentItemPublisher: AnyPublisher<MediaItem, Never> { get }
    var isSharingPublisher: AnyPublisher<Bool, Never> { get }
    var errorPublisher: AnyPublisher<ErrorMessage, Never> { get }

    func item(before item: MediaItem) -> MediaItem?
    func item(after item: MediaItem) -> MediaItem?
    func didShow(_ item: MediaItem)
    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error>
    func share()
    func close()
}

@MainActor
final class PhotoViewerViewModel: PhotoViewerViewModelProtocol {
    // MARK: - Properties
    var currentItemPublisher: AnyPublisher<MediaItem, Never> {
        currentItem.removeDuplicates().eraseToAnyPublisher()
    }
    var isSharingPublisher: AnyPublisher<Bool, Never> { isSharing.eraseToAnyPublisher() }
    var errorPublisher: AnyPublisher<ErrorMessage, Never> { errors.eraseToAnyPublisher() }

    private let currentItem: CurrentValueSubject<MediaItem, Never>
    private let isSharing = CurrentValueSubject<Bool, Never>(false)
    private let errors = PassthroughSubject<ErrorMessage, Never>()
    private var items: any MediaList
    private var currentIndex: Int
    private var shareTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    private let albumID: String
    private let interactor: PhotoViewerInteractorProtocol
    private let wireFrame: PhotoViewerWireFrameProtocol

    // MARK: - Lifecycle
    init(items: any MediaList,
         startIndex: Int,
         albumID: String,
         interactor: PhotoViewerInteractorProtocol,
         wireFrame: PhotoViewerWireFrameProtocol) {
        self.items = items
        self.albumID = albumID
        self.interactor = interactor
        self.wireFrame = wireFrame
        currentIndex = startIndex
        currentItem = CurrentValueSubject(items.item(at: startIndex))
        interactor.libraryDidChange
            .sink { [weak self] change in self?.follow(change) }
            .store(in: &cancellables)
    }

    deinit {
        shareTask?.cancel()
    }

    // MARK: - PhotoViewerViewModelProtocol
    func item(before item: MediaItem) -> MediaItem? {
        neighbor(of: item, offset: -1)
    }

    func item(after item: MediaItem) -> MediaItem? {
        neighbor(of: item, offset: 1)
    }

    func didShow(_ item: MediaItem) {
        currentIndex = items.index(ofItemWithID: item.id) ?? currentIndex
        currentItem.send(item)
        [self.item(before: item), self.item(after: item)]
            .compactMap { $0 }
            .forEach(interactor.prepareContent)
    }

    func content(for item: MediaItem) -> AsyncThrowingStream<MediaContentEvent, Error> {
        interactor.content(for: item)
    }

    func share() {
        guard !isSharing.value else { return }
        isSharing.send(true)
        let item = currentItem.value
        shareTask = Task { [weak self, interactor] in
            do {
                let url = try await interactor.exportFile(for: item)
                self?.wireFrame.showShareSheet(for: url)
            } catch is CancellationError {
                // The viewer was closed. There is nothing to report.
            } catch {
                self?.errors.send(ErrorMessage(error))
            }
            self?.isSharing.send(false)
        }
    }

    func close() {
        wireFrame.close()
    }

    // MARK: - Private methods
    private func neighbor(of item: MediaItem, offset: Int) -> MediaItem? {
        guard let index = items.index(ofItemWithID: item.id) else { return nil }
        let neighborIndex = index + offset
        return (0..<items.count).contains(neighborIndex) ? items.item(at: neighborIndex) : nil
    }

    private func follow(_ change: any LibraryChange) {
        guard let listChange = change.change(for: items, inAlbumWithID: albumID) else { return }
        items = listChange.list
        guard items.count > 0 else {
            wireFrame.close()
            return
        }
        // Stays on the same item if it still exists, and otherwise moves to the one that took its place.
        currentIndex = items.index(ofItemWithID: currentItem.value.id) ?? min(currentIndex, items.count - 1)
        currentItem.send(items.item(at: currentIndex))
    }
}
