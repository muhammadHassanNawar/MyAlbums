//
//  SampleApp.swift
//  MyAlbumsUITests
//

import XCTest

/// Starts the app with sample photos, so that no test needs a server or a photo library.
@MainActor
struct SampleApp {
    let app = XCUIApplication()

    init(_ scenario: String = "standard", language: String = "en", arguments: [String] = []) {
        app.launchEnvironment["SAMPLE_LIBRARY"] = scenario
        app.launchArguments = ["-AppleLanguages", "(\(language))", "-AppleLocale", language] + arguments
    }

    @discardableResult
    func launch() -> SampleApp {
        app.launch()
        return self
    }

    var albums: XCUIElementQuery { app.cells.matching(identifier: "AlbumCell") }
    var photos: XCUIElementQuery { app.descendants(matching: .any).matching(identifier: "PhotoCell") }
    var viewerImage: XCUIElement { app.images["ViewerImage"].firstMatch }

    func openFirstAlbum(file: StaticString = #filePath, line: UInt = #line) {
        albums.firstMatch.waitAndTap(file: file, line: line)
        XCTAssertTrue(photos.firstMatch.waitForExistence(timeout: 10), file: file, line: line)
    }

    func openFirstPhoto(file: StaticString = #filePath, line: UInt = #line) {
        openFirstAlbum(file: file, line: line)
        photos.firstMatch.waitAndTap(file: file, line: line)
        XCTAssertTrue(viewerImage.waitForExistence(timeout: 10), file: file, line: line)
    }
}

@MainActor
extension XCUIElement {
    func waitAndTap(timeout: TimeInterval = 10, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(waitForExistence(timeout: timeout), "\(self) should appear", file: file, line: line)
        tap()
    }
}
