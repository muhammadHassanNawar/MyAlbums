//
//  PerformanceUITests.swift
//  MyAlbumsUITests
//

import XCTest

/// Measures the app with an album of 10,000 sample photos.
@MainActor
final class PerformanceUITests: XCTestCase {
    func testLaunch() {
        let sample = SampleApp()
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            sample.launch()
        }
    }

    func testScrollingLargeAlbum() {
        let sample = SampleApp("large").launch()
        sample.openFirstAlbum()
        let options = XCTMeasureOptions()
        options.invocationOptions = [.manuallyStop]
        let grid = sample.app.collectionViews["PhotoGrid"]
        let metrics: [XCTMetric] = [
            XCTOSSignpostMetric.scrollingAndDecelerationMetric, XCTMemoryMetric(application: sample.app)
        ]
        measure(metrics: metrics, options: options) {
            grid.swipeUp(velocity: .fast)
            stopMeasuring()
            grid.swipeDown(velocity: .fast)
        }
    }
}
