//
//  AccessTests.swift
//  MyAlbumsTests
//

import Foundation
import Photos
import Testing
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct AccessTests {
        private let switcher = LibrarySwitcherMock()

        @Test(arguments: [LibraryAccess.full, .limited])
        func grantedAccessShowsAlbums(_ access: LibraryAccess) async throws {
            let library = DemoAlbumLibrary.fixture(access: .notDetermined, accessAfterRequest: access)
            let content = try await AlbumsInteractor(library: library).loadAlbums(isRefresh: false)
            #expect(content.albums.count == 2)
            #expect(library.access == access)
        }

        @Test(arguments: [LibraryAccess.denied, .restricted])
        func refusedAccessIsAnError(_ access: LibraryAccess) async throws {
            let library = DemoAlbumLibrary.fixture(access: .notDetermined, accessAfterRequest: access)
            await #expect(throws: LibraryError.accessDenied) {
                _ = try await AlbumsInteractor(library: library).loadAlbums(isRefresh: false)
            }
        }

        @Test func welcomeAsksOnlyWhenTheUserChoosesPhotos() async {
            let library = DemoAlbumLibrary.fixture(access: .notDetermined, accessAfterRequest: .denied)
            let viewModel = WelcomeViewModel(photoLibrary: library, switcher: switcher)
            viewModel.chooseDemo()
            #expect(switcher.source == .demo)
            #expect(library.access == .notDetermined)

            await viewModel.choosePhotos()
            #expect(switcher.source == .photos)
            #expect(library.access == .denied)
        }

        @Test func accessChangedInSettingsLoadsAgain() async throws {
            let library = DemoAlbumLibrary.fixture(access: .denied)
            let viewModel = AlbumsViewModel(source: .photos,
                                            interactor: AlbumsInteractor(library: library),
                                            wireFrame: AlbumsWireFrameMock())
            viewModel.load(isRefresh: false)
            try await waitUntil { viewModel.statePublisher.latest == .failed(ErrorMessage(LibraryError.accessDenied)) }

            library.simulateAccess(.full)
            viewModel.checkAccess()
            try await waitUntil { viewModel.numberOfAlbums == 2 }

            library.simulateAccess(.denied)
            viewModel.checkAccess()
            try await waitUntil { viewModel.statePublisher.latest == .failed(ErrorMessage(LibraryError.accessDenied)) }
            #expect(viewModel.numberOfAlbums == 0)
        }

        @Test func systemStatusIsTranslated() {
            #expect(LibraryAccess(.authorized) == .full)
            #expect(LibraryAccess(.limited) == .limited)
            #expect(LibraryAccess(.denied) == .denied)
            #expect(LibraryAccess(.restricted) == .restricted)
            #expect(LibraryAccess(.notDetermined) == .notDetermined)
        }

        @Test func systemErrorsAreTranslated() {
            func translated(_ code: PHPhotosError.Code) -> LibraryError? {
                PhotoKitEditor.translate(PHPhotosError(code)) as? LibraryError
            }
            #expect(translated(.accessUserDenied) == .accessDenied)
            #expect(translated(.notEnoughSpace) == .notEnoughStorage)
            #expect(translated(.networkError) == .cloudUnavailable)
            #expect(PhotoKitEditor.translate(PHPhotosError(.userCancelled)) is CancellationError)
            #expect(PhotoKitEditor.translate(TestError()) as? LibraryError == .changeFailed)
            #expect(PhotoKitMediaLoader.translate(nil, isInCloud: true) as? LibraryError == .cloudUnavailable)
            #expect(PhotoKitMediaLoader.translate(nil, isInCloud: false) as? LibraryError == .photoUnavailable)
        }
    }
}
