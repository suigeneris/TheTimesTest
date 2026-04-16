//
//  UserCellModel.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//

import Foundation

nonisolated struct UserCellModel: Hashable, Sendable {
    let userID: Int
    let displayName: String
    let reputationText: String
    let profileImageURL: URL?
    var isFollowed: Bool

    func hash(into hasher: inout Hasher) { hasher.combine(userID) }
    static func == (lhs: UserCellModel, rhs: UserCellModel) -> Bool { lhs.userID == rhs.userID }
}

extension UserCellModel {
    init(user: User, isFollowed: Bool) {
        self.userID = user.userID
        self.displayName = user.displayName
        self.reputationText = UserCellModel.formatReputation(user.reputation)
        self.profileImageURL = user.profileImage
        self.isFollowed = isFollowed
    }

    static func formatReputation(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let number = formatter.string(from: NSNumber(value: value)) ?? "\(value)"
        return "\(number) reputation"
    }
}

