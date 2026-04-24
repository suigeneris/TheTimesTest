//
//  UsersViewModelTests.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//


import XCTest
@testable import TheTimesTest

@MainActor
final class UsersViewModelTests: XCTestCase {

    var api: MockAPIClient!
    var store: InMemoryFollowStore!
    var sut: UsersViewModel!

    override func setUp() {
        super.setUp()
        api = MockAPIClient()
        store = InMemoryFollowStore()
        sut = UsersViewModel(apiClient: api, followStore: store)
    }

    private func sampleUsers() -> [User] {
        [
            User(userID: 1, displayName: "Alice", reputation: 100,
                 location: nil, profileImage: nil,
                 link: URL(string: "https://s.com/1")!),
            User(userID: 2, displayName: "Bob", reputation: 50,
                 location: nil, profileImage: nil,
                 link: URL(string: "https://s.com/2")!)
        ]
    }

    func test_load_success_publishesLoadedWithMergedFollowState() async {
        let page = Page(items: sampleUsers(), hasMore: false)
        api.result = .success(page)
        store.setFollowed(true, id: 2)

        var captured: [UsersViewModel.State] = []
        sut.onStateChange = { captured.append($0) }

        await sut.load()

        XCTAssertEqual(captured.count, 2)
        XCTAssertEqual(captured.first, .loading)
        guard case let .loaded(models, _) = captured.last else { return XCTFail("expected loaded") }
        XCTAssertEqual(models.map(\.userID), [1, 2])
        XCTAssertEqual(models.map(\.isFollowed), [false, true])
    }

    func test_load_emptyArray_publishesLoadedEmpty() async {
        let page = Page(items: [User](), hasMore: false)

        api.result = .success(page)
        var last: UsersViewModel.State?
        sut.onStateChange = { last = $0 }
        await sut.load()
        guard case let .loaded(models, _) = last else { return XCTFail("expected loaded") }
        XCTAssertTrue(models.isEmpty)
    }

    func test_load_offlineError_publishesErrorOffline() async {
        api.result = .failure(APIError.offline)
        var last: UsersViewModel.State?
        sut.onStateChange = { last = $0 }
        await sut.load()
        guard case let .error(message) = last else { return XCTFail("expected error") }
        XCTAssertEqual(message, "You appear to be offline.")
    }

    func test_load_serverError_publishesErrorGeneric() async {
        api.result = .failure(APIError.server(statusCode: 500))
        var last: UsersViewModel.State?
        sut.onStateChange = { last = $0 }
        await sut.load()
        guard case let .error(message) = last else { return XCTFail("expected error") }
        XCTAssertEqual(message, "Something went wrong. Please try again.")
    }

    func test_load_decodingError_publishesErrorGeneric() async {
        api.result = .failure(APIError.decoding)
        var last: UsersViewModel.State?
        sut.onStateChange = { last = $0 }
        await sut.load()
        guard case let .error(message) = last else { return XCTFail("expected error") }
        XCTAssertEqual(message, "Unexpected response from server.")
    }

    func test_toggleFollow_flipsStateAndPersists() async {
        let page = Page(items: sampleUsers(), hasMore: false)
        api.result = .success(page)
        await sut.load()

        var latest: UsersViewModel.State?
        sut.onStateChange = { latest = $0 }

        sut.toggleFollow(userID: 1)

        guard case let .loaded(models, _) = latest else { return XCTFail("expected loaded") }
        XCTAssertEqual(models.first(where: { $0.userID == 1 })?.isFollowed, true)
        XCTAssertEqual(store.followedIDs(), [1])
    }

    func test_toggleFollow_twice_returnsToUnfollowed() async {
        let page = Page(items: sampleUsers(), hasMore: false)
        api.result = .success(page)
        await sut.load()
        sut.toggleFollow(userID: 1)
        sut.toggleFollow(userID: 1)
        XCTAssertTrue(store.followedIDs().isEmpty)
    }
}
