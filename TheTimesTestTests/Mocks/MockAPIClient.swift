//
//  MockAPIClient.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//

import Foundation
@testable import TheTimesTest

final class MockAPIClient: UsersAPIClient {

    var result: Result<Page<User>, Error> = .success(Page(items: [], hasMore: false))
    private(set) var callCount = 0

    func fetchTopUsers(page: Int, pageSize: Int) async throws -> Page<User> {
        callCount += 1
        return try result.get()
    }
}
