//
//  Music_playerUITests.swift
//  Music playerUITests
//
//  Created by Абылайхан Бегимкулов on 07.11.2025.
//

import XCTest

final class Music_playerUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false

    }

    override func tearDownWithError() throws {
    }

    @MainActor
    func testExample() throws {
        let app = XCUIApplication()
        app.launch()

    }

    @MainActor
    func testLaunchPerformance() throws {
        if #available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 7.0, *) {
            measure(metrics: [XCTApplicationLaunchMetric()]) {
                XCUIApplication().launch()
            }
        }
    }

    @MainActor
    func testPlayFirstTrack() throws {
        let app = XCUIApplication()
        app.launch()

        let playButton = app.buttons["playPauseButton"]
        XCTAssertTrue(playButton.waitForExistence(timeout: 5), "Play button not found.")
        
        let titleLabel = app.staticTexts["trackTitleLabel"]
        XCTAssertTrue(titleLabel.exists, "Track title missing.")
        
        let artwork = app.images["albumImageView"]
        XCTAssertTrue(artwork.exists, "Artwork missing.")
        
        playButton.tap()
        
        XCTAssertTrue(app.sliders["seekSlider"].exists, "Seek slider missing.")
        XCTAssertTrue(app.buttons["nextButton"].exists, "Next button missing.")
        XCTAssertTrue(app.buttons["prevButton"].exists, "Previous button missing.")
        XCTAssertTrue(app.buttons["shuffleButton"].exists, "Shuffle button missing.")
        XCTAssertTrue(app.buttons["repeatButton"].exists, "Repeat button missing.")
    }
}
