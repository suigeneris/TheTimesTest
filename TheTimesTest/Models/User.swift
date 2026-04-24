//
//  User.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//


import Foundation

struct UsersResponse: Decodable, Equatable {
    let items: [User]
    let hasMore: Bool

    enum CodingKeys: String, CodingKey {
        case items
        case hasMore = "has_more"
    }
}

struct User: Decodable, Equatable, Hashable {
    let userID: Int
    let displayName: String
    let reputation: Int
    let location: String?
    let profileImage: URL?
    let link: URL

    enum CodingKeys: String, CodingKey {
        case userID = "user_id"
        case displayName = "display_name"
        case reputation
        case location
        case profileImage = "profile_image"
        case link
    }
}
