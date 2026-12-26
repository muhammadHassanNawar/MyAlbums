//
//  ScreenshotUITests.swift
//  MyAlbumsUITests
//

import XCTest

/// Takes the pictures for the README. It is skipped unless the scheme sets SCREENSHOTS_DIR.
@MainActor
final class ScreenshotUITests: XCTestCase {
    private var folder: URL?

    override func setUp() async throws {
        let path = ProcessInfo.processInfo.environment["SCREENSHOTS_DIR"]
        try XCTSkipIf(path == nil, "Set SCREENSHOTS_DIR to take screenshots")
        folder = path.map { URL(fileURLWithPath: $0, isDirectory: true) }
    }

    func testTakeScreenshots() throws {
        guard UIDevice.current.userInterfaceIdiom == .phone else { return try takeIPadScreenshot() }
        let sample = SampleApp().launch()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
        try save("albums")
        sample.openFirstAlbum()
        try save("grid")
        sample.app.buttons["SelectButton"].tap()
        (0..<3).forEach { sample.photos.element(boundBy: $0).tap() }
        try save("editing")
        sample.app.navigationBars.buttons["Cancel"].firstMatch.tap()
        sample.photos.element(boundBy: 1).tap()
        XCTAssertTrue(sample.viewerImage.waitForExistence(timeout: 10))
        try save("viewer")

        let arabic = SampleApp(language: "ar").launch()
        XCTAssertTrue(arabic.albums.firstMatch.waitForExistence(timeout: 10))
        try save("arabic")

        XCUIDevice.shared.appearance = .dark
        defer { XCUIDevice.shared.appearance = .light }
        let dark = SampleApp().launch()
        XCTAssertTrue(dark.albums.firstMatch.waitForExistence(timeout: 10))
        try save("dark")
    }

    private func takeIPadScreenshot() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        let sample = SampleApp().launch()
        sample.openFirstAlbum()
        try save("ipad")
    }

    private func save(_ name: String) throws {
        // Lets animations and images settle.
        Thread.sleep(forTimeInterval: 2)
        guard let folder = folder else { return }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
