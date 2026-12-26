//
//  FlowUITests.swift
//  MyAlbumsUITests
//

import XCTest

/// The main things a user does, with sample photos.
@MainActor
final class FlowUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testBrowseSearchOpenAndSwipe() {
        let sample = SampleApp().launch()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
        XCTAssertEqual(sample.albums.count, 5)

        let albumSearch = sample.app.searchFields.firstMatch
        albumSearch.waitAndTap()
        albumSearch.typeText("seaside\n")
        XCTAssertTrue(sample.albums.element(boundBy: 1).waitForNonExistence(timeout: 5))
        sample.openFirstAlbum()

        let photoSearch = sample.app.searchFields["Search by title"]
        photoSearch.waitAndTap()
        photoSearch.typeText("seaside 12\n")
        XCTAssertTrue(sample.photos.element(boundBy: 1).waitForNonExistence(timeout: 5))
        sample.app.buttons["close"].firstMatch.tapIfExists()
        sample.app.buttons["Cancel"].firstMatch.tapIfExists()

        sample.photos.element(boundBy: 0).waitAndTap()
        XCTAssertTrue(sample.app.navigationBars["Seaside 1"].waitForExistence(timeout: 5))
        sample.app.swipeLeft()
        XCTAssertTrue(sample.app.navigationBars["Seaside 2"].waitForExistence(timeout: 5))
        sample.app.swipeRight()
        XCTAssertTrue(sample.app.navigationBars["Seaside 1"].waitForExistence(timeout: 5))
        sample.app.buttons["CloseButton"].waitAndTap()
        XCTAssertTrue(sample.viewerImage.waitForNonExistence(timeout: 5))
    }

    func testCreateRenameAndDeleteAlbum() {
        let sample = SampleApp().launch()
        sample.app.buttons["NewAlbumButton"].waitAndTap()
        XCTAssertFalse(sample.app.alerts.buttons["Create"].isEnabled, "A name is required")
        sample.app.textFields["AlbumNameField"].typeText("Family")
        sample.app.alerts.buttons["Create"].tap()

        let album = sample.albums.matching(NSPredicate(format: "label == 'Family'")).firstMatch
        XCTAssertTrue(album.waitForExistence(timeout: 5))
        album.swipeLeft()
        sample.app.buttons["Rename"].waitAndTap()
        sample.app.textFields["AlbumNameField"].typeText(" 2026")
        sample.app.alerts.buttons["Save"].tap()

        let renamed = sample.albums.matching(NSPredicate(format: "label == 'Family 2026'")).firstMatch
        XCTAssertTrue(renamed.waitForExistence(timeout: 5))
        sample.app.buttons["Undo"].waitAndTap()
        XCTAssertTrue(album.waitForExistence(timeout: 5))

        album.swipeLeft()
        sample.app.buttons["Delete Album"].firstMatch.waitAndTap()
        XCTAssertTrue(sample.app.alerts.staticTexts["Only the album is deleted. Its photos stay in your library."]
            .waitForExistence(timeout: 5))
        sample.app.alerts.buttons["Delete Album"].tap()
        XCTAssertTrue(album.waitForNonExistence(timeout: 5))
    }

    func testRemovePhotosAndUndo() {
        let sample = SampleApp().launch()
        sample.openFirstAlbum()
        let first = sample.photos.matching(NSPredicate(format: "label ENDSWITH 'Mountains 1'")).firstMatch
        XCTAssertTrue(first.waitForExistence(timeout: 5))

        sample.app.buttons["SelectButton"].waitAndTap()
        sample.photos.element(boundBy: 0).tap()
        sample.photos.element(boundBy: 1).tap()
        sample.app.buttons["Remove 2 items from Album"].waitAndTap()
        sample.app.alerts.buttons["Remove"].waitAndTap()
        XCTAssertTrue(first.waitForNonExistence(timeout: 5))
        sample.app.buttons["Undo"].waitAndTap()
        XCTAssertTrue(first.waitForExistence(timeout: 5))
    }

    func testAddPhotosToEmptyAlbum() {
        let sample = SampleApp().launch()
        sample.albums.matching(NSPredicate(format: "label == 'Ideas'")).firstMatch.waitAndTap()
        XCTAssertTrue(sample.app.staticTexts["This album is empty."].waitForExistence(timeout: 5))
        sample.app.buttons["AddPhotosButton"].waitAndTap()
        XCTAssertFalse(sample.app.buttons["PickerDoneButton"].isEnabled)
        sample.photos.element(boundBy: 3).waitAndTap()
        sample.app.buttons["PickerDoneButton"].tap()
        XCTAssertTrue(sample.app.staticTexts["1 item added"].waitForExistence(timeout: 5))
        XCTAssertEqual(sample.photos.count, 1)
    }

    func testFirstLaunchExplainsAccess() {
        let sample = SampleApp("firstLaunch").launch()
        XCTAssertTrue(sample.app.staticTexts["Your albums in one place"].waitForExistence(timeout: 10))
        sample.app.buttons["Use My Photos"].tap()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
    }

    func testDeniedAccessLeadsToSettings() {
        let sample = SampleApp("denied").launch()
        XCTAssertTrue(sample.app.staticTexts["No access to your photos"].waitForExistence(timeout: 10))
        XCTAssertTrue(sample.app.buttons["Open Settings"].exists)
        sample.app.buttons["Explore the Demo"].tap()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
    }

    func testLimitedAccessOffersMorePhotos() {
        let sample = SampleApp("limited").launch()
        XCTAssertTrue(sample.app.buttons["Choose More Photos"].waitForExistence(timeout: 10))
        XCTAssertTrue(sample.albums.firstMatch.exists)
    }

    func testErrorThenRetry() {
        let sample = SampleApp("failsOnce").launch()
        XCTAssertTrue(sample.app.staticTexts["No internet connection"].waitForExistence(timeout: 10))
        sample.app.buttons["Try Again"].tap()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
        XCTAssertFalse(sample.app.staticTexts["No internet connection"].exists)
    }

    func testArabicReadsRightToLeft() {
        let sample = SampleApp(language: "ar").launch()
        XCTAssertTrue(sample.app.navigationBars["الألبومات"].waitForExistence(timeout: 10))
        let more = sample.app.buttons["MoreButton"]
        XCTAssertLessThan(more.frame.midX, sample.app.frame.midX, "Trailing buttons sit on the left")
        // 24 takes the plural form that Arabic uses from 11 to 99.
        XCTAssertEqual(sample.albums.firstMatch.value as? String, "24 عنصرًا")

        // The first photo of a row is on the right.
        sample.openFirstAlbum()
        XCTAssertGreaterThan(sample.photos.element(boundBy: 0).frame.midX, sample.photos.element(boundBy: 1).frame.midX)
    }

    func testIPadShowsAlbumsAndPhotosTogether() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad, "Only the iPad has room for two columns")
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        let sample = SampleApp().launch()
        sample.openFirstAlbum()
        XCTAssertTrue(sample.albums.firstMatch.isHittable)
        XCTAssertTrue(sample.photos.firstMatch.isHittable)

        let target = sample.albums.matching(NSPredicate(format: "label == 'Ideas'")).firstMatch
        sample.photos.firstMatch.press(forDuration: 1.2, thenDragTo: target)
        XCTAssertTrue(sample.app.staticTexts["1 item added"].waitForExistence(timeout: 5))
        XCTAssertEqual(target.value as? String, "1 item")
    }
}

@MainActor
private extension XCUIElement {
    func tapIfExists() {
        if exists, isHittable { tap() }
    }
}
