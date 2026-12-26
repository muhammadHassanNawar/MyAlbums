//
//  AccessibilityUITests.swift
//  MyAlbumsUITests
//

import XCTest

/// Runs the system's accessibility audit on every main screen.
@MainActor
final class AccessibilityUITests: XCTestCase {
    func testAlbums() throws {
        let sample = SampleApp().launch()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
        try sample.app.performAccessibilityAudit()
    }

    func testPhotoGrid() throws {
        let sample = SampleApp().launch()
        sample.openFirstAlbum()
        try sample.app.performAccessibilityAudit()
    }

    func testViewer() throws {
        let sample = SampleApp().launch()
        sample.openFirstPhoto()
        try sample.app.performAccessibilityAudit()
    }

    func testWelcome() throws {
        let sample = SampleApp("firstLaunch").launch()
        XCTAssertTrue(sample.app.buttons["Use My Photos"].waitForExistence(timeout: 10))
        try sample.app.performAccessibilityAudit()
    }

    func testDeniedAccess() throws {
        let sample = SampleApp("denied").launch()
        XCTAssertTrue(sample.app.buttons["Open Settings"].waitForExistence(timeout: 10))
        try sample.app.performAccessibilityAudit()
    }

    func testLimitedAccess() throws {
        let sample = SampleApp("limited").launch()
        XCTAssertTrue(sample.app.buttons["Choose More Photos"].waitForExistence(timeout: 10))
        try sample.app.performAccessibilityAudit()
    }

    func testPrivacy() throws {
        let sample = SampleApp().launch()
        sample.app.buttons["MoreButton"].waitAndTap()
        sample.app.buttons["Privacy"].waitAndTap()
        XCTAssertTrue(sample.app.staticTexts["Your photos stay with you"].waitForExistence(timeout: 5))
        try sample.app.performAccessibilityAudit()
    }

    func testArabicAlbums() throws {
        let sample = SampleApp(language: "ar").launch()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
        try sample.app.performAccessibilityAudit()
    }

    func testLargestText() throws {
        let size = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        let sample = SampleApp(arguments: size).launch()
        XCTAssertTrue(sample.albums.firstMatch.waitForExistence(timeout: 10))
        try sample.app.performAccessibilityAudit()
    }
}
