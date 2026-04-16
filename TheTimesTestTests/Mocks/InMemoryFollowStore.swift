//
//  InMemoryFollowStore.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//

import Foundation
@testable import TheTimesTest

final class InMemoryFollowStore: FollowStoring {
    private var ids: Set<Int> = []
    func followedIDs() -> Set<Int> { ids }
    func setFollowed(_ isFollowed: Bool, id: Int) {
        if isFollowed { ids.insert(id) } else { ids.remove(id) }
    }
}
