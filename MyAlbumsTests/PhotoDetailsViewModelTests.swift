//
//  PhotoDetailsViewModelTests.swift
//  MyAlbumsTests
//

import XCTest
@testable import MyAlbums

@MainActor
final class PhotoDetailsViewModelTests: XCTestCase {
    func testActionsAreForwardedToWireFrame() {
        let photo = Photo.fixture(title: "Red sunset")
        let wireFrame = PhotoDetailsWireFrameMock()
        let viewModel = PhotoDetailsViewModel(photo: photo, wireFrame: wireFrame)

        viewModel.didTapShare()
        viewModel.didTapClose()

        XCTAssertEqual(wireFrame.sharedURLs, [photo.url])
        XCTAssertEqual(wireFrame.dismissCount, 1)
    }
}
