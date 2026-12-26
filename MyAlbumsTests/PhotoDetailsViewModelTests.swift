//
//  PhotoDetailsViewModelTests.swift
//  MyAlbumsTests
//

import Testing
import Foundation
@testable import MyAlbums

extension UnitTests {
    @MainActor
    struct PhotoDetailsViewModelTests {
        @Test func actionsAreForwardedToWireFrame() {
            let photo = Photo.fixture(title: "Red sunset")
            let wireFrame = PhotoDetailsWireFrameMock()
            let viewModel = PhotoDetailsViewModel(photo: photo, wireFrame: wireFrame)

            viewModel.didTapShare()
            viewModel.didTapClose()

            #expect(wireFrame.sharedURLs == [photo.url])
            #expect(wireFrame.dismissCount == 1)
        }
    }
}
