//
//  MainFlowUITests.swift
//  MyAlbumsUITests
//

import XCTest

/// Walks through the whole app against the live API, so it needs an internet connection.
@MainActor
final class MainFlowUITests: XCTestCase {
    private let timeout: TimeInterval = 30

    func testBrowseSearchAndOpenPhoto() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launch()

        let album = app.cells.matching(identifier: "AlbumCell").firstMatch
        XCTAssertTrue(album.waitForExistence(timeout: timeout), "Albums should load")
        try saveScreenshot(named: "profile")
        album.tap()

        let photos = app.descendants(matching: .any).matching(identifier: "PhotoCell")
        XCTAssertTrue(photos.firstMatch.waitForExistence(timeout: timeout), "Photos should load")
        waitForImages()
        try saveScreenshot(named: "album")

        // Search for the title of the third photo, then open the first result.
        let label = photos.element(boundBy: 2).label
        let title = label.replacingOccurrences(of: "Photo, ", with: "")
        let searchField = app.searchFields.firstMatch
        searchField.tap()
        searchField.typeText(title.uppercased())
        let result = photos.firstMatch
        XCTAssertEqual(result.label, label)
        waitForImages()
        try saveScreenshot(named: "search")
        result.tap()

        let photo = app.images["ViewerImage"].firstMatch
        XCTAssertTrue(photo.waitForExistence(timeout: timeout), "The photo that was tapped should open")
        waitForImages()
        try saveScreenshot(named: "photo")

        app.buttons["Close"].firstMatch.tap()
        XCTAssertTrue(photo.waitForNonExistence(timeout: timeout), "The photo should close")
    }

    /// Images arrive after the cells do, and there is nothing in the UI that marks the end.
    private func waitForImages() {
        Thread.sleep(forTimeInterval: 4)
    }

    /// Attaches a screenshot to the test report. When SCREENSHOTS_DIR is set in the scheme's
    /// test environment, it also writes the file there, which updates the images in the README.
    private func saveScreenshot(named name: String) throws {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        guard let directory = ProcessInfo.processInfo.environment["SCREENSHOTS_DIR"] else { return }
        let directoryURL = URL(fileURLWithPath: directory, isDirectory: true)
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        try screenshot.pngRepresentation.write(to: directoryURL.appendingPathComponent("\(name).png"))
    }
}
