//
//  Music_playerTests.swift
//  Music playerTests
//
//  Created by Абылайхан Бегимкулов on 07.11.2025.
//

import Testing
@testable import Music_player

struct Music_playerTests {

    @Test func example() async throws {
    }

    @Test func testBundleTracksDiscovery() async throws {
        let urls = ViewController.bundleTrackURLs()
        #expect(urls.count > 0, "Add audio files to the 'tracks' folder and ensure Target Membership is enabled.")
    }

    @Test func testHasAtLeastOneAudioExtensionRecognized() async throws {
        let urls = ViewController.bundleTrackURLs()
        let exts = Set(urls.map { $0.pathExtension.lowercased() })
        #expect(exts.subtracting(["mp3","m4a","aac","wav","caf"]).isEmpty, "Unexpected extensions present.")
    }

}
