//
//  PhotoLibraryUITests.swift
//  MyAlbumsUITests
//

import XCTest

/// Uses the real photo library of a simulator. It only edits an album that it creates itself, and
/// it never runs on a device, so it cannot touch anyone's photos.
@MainActor
final class PhotoLibraryUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    private let app = XCUIApplication()
    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    private var albums: XCUIElementQuery { app.cells.matching(identifier: "AlbumCell") }
    private var photos: XCUIElementQuery { app.descendants(matching: .any).matching(identifier: "PhotoCell") }

    func testBrowseAndEditRealLibrary() throws {
        #if targetEnvironment(simulator)
        allowAccess()
        let name = "UI Test \(Int(Date().timeIntervalSince1970))"
        let album = createAlbum(named: name)
        album.waitAndTap()
        addThreePhotos()
        moveFirstPhotoToEndAndUndo()
        removePhotoAndUndo()

        photos.element(boundBy: 0).tap()
        XCTAssertTrue(app.images["ViewerImage"].firstMatch.waitForExistence(timeout: 10))
        app.buttons["CloseButton"].tap()
        app.navigationBars.buttons["Albums"].waitAndTap()
        delete(album)
        #else
        throw XCTSkip("Runs only in the simulator")
        #endif
    }

    // MARK: - Steps
    private func allowAccess() {
        // An empty source makes the app start as if it were the first time.
        app.launchArguments = ["-AppleLanguages", "(en)", "-librarySource", ""]
        app.resetAuthorizationStatus(for: .photos)
        app.launch()
        app.buttons["Use My Photos"].waitAndTap()
        springboard.buttons["Allow Full Access"].waitAndTap()
        XCTAssertTrue(albums.firstMatch.waitForExistence(timeout: 20))
    }

    private func createAlbum(named name: String) -> XCUIElement {
        app.buttons["NewAlbumButton"].tap()
        app.textFields["AlbumNameField"].typeText(name)
        app.alerts.buttons["Create"].tap()
        let album = albums.matching(NSPredicate(format: "label == %@", name)).firstMatch
        for _ in 0..<5 where !album.waitForExistence(timeout: 2) { app.swipeUp() }
        return album
    }

    private func addThreePhotos() {
        app.buttons["AddPhotosButton"].waitAndTap()
        XCTAssertTrue(photos.element(boundBy: 2).waitForExistence(timeout: 10))
        (0..<3).forEach { photos.element(boundBy: $0).tap() }
        app.buttons["PickerDoneButton"].tap()
        XCTAssertTrue(app.staticTexts["3 items added"].waitForExistence(timeout: 10))
        XCTAssertEqual(photos.count, 3)
    }

    private func moveFirstPhotoToEndAndUndo() {
        let labels = visibleLabels
        photos.element(boundBy: 0).press(forDuration: 1.2, thenDragTo: photos.element(boundBy: 2))
        XCTAssertTrue(app.staticTexts["Photo moved"].waitForExistence(timeout: 10))
        XCTAssertEqual(visibleLabels, [labels[1], labels[2], labels[0]])
        app.buttons["Undo"].tap()
        XCTAssertTrue(app.staticTexts["Photo moved"].waitForNonExistence(timeout: 10))
        XCTAssertEqual(visibleLabels, labels)
    }

    private func removePhotoAndUndo() {
        let labels = visibleLabels
        app.buttons["SelectButton"].tap()
        photos.element(boundBy: 1).tap()
        app.buttons["RemoveButton"].tap()
        app.alerts.buttons["Remove"].waitAndTap()
        XCTAssertTrue(app.staticTexts["1 item removed"].waitForExistence(timeout: 10))
        XCTAssertEqual(photos.count, 2)
        app.buttons["Undo"].tap()
        XCTAssertTrue(photos.element(boundBy: 2).waitForExistence(timeout: 10))
        XCTAssertEqual(visibleLabels, labels)
    }

    /// Deletes only the album. The system asks once more.
    private func delete(_ album: XCUIElement) {
        album.swipeLeft()
        app.buttons["Delete Album"].firstMatch.waitAndTap()
        app.alerts.buttons["Delete Album"].waitAndTap()
        springboard.buttons["Delete"].waitAndTap()
        XCTAssertTrue(album.waitForNonExistence(timeout: 10))
    }

    private var visibleLabels: [String] {
        (0..<photos.count).map { photos.element(boundBy: $0).label }
    }
}
