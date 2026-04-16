//
//  FileFollowStoreTests.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//


import XCTest
@testable import TheTimesTest

final class FileFollowStoreTests: XCTestCase {

    var tempDir: URL!
    var fileURL: URL!

    override func setUpWithError() throws {
        tempDir = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        fileURL = tempDir.appendingPathComponent("followed.json")
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDir)
    }

    func test_empty_whenNoFileExists() {
        let sut = FileFollowStore(fileURL: fileURL)
        XCTAssertTrue(sut.followedIDs().isEmpty)
    }

    func test_setFollowed_thenRead_roundTrips() {
        let sut = FileFollowStore(fileURL: fileURL)
        sut.setFollowed(true, id: 22656)
        sut.setFollowed(true, id: 99)
        XCTAssertEqual(sut.followedIDs(), [22656, 99])
    }

    func test_unfollow_removesID() {
        let sut = FileFollowStore(fileURL: fileURL)
        sut.setFollowed(true, id: 22656)
        sut.setFollowed(false, id: 22656)
        XCTAssertTrue(sut.followedIDs().isEmpty)
    }

    func test_persistsAcrossInstances() {
        let first = FileFollowStore(fileURL: fileURL)
        first.setFollowed(true, id: 42)

        let second = FileFollowStore(fileURL: fileURL)
        XCTAssertEqual(second.followedIDs(), [42])
    }
}
