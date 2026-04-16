//
//  Endpoint.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 15/04/2026.
//

import Foundation

struct Endpoint {
    let url: URL

    static let topUsers: Endpoint = {
        var components = URLComponents(string: "https://api.stackexchange.com/2.2/users")!
        components.queryItems = [
            URLQueryItem(name: "page", value: "1"),
            URLQueryItem(name: "pagesize", value: "20"),
            URLQueryItem(name: "order", value: "desc"),
            URLQueryItem(name: "sort", value: "reputation"),
            URLQueryItem(name: "site", value: "stackoverflow")
        ]
        return Endpoint(url: components.url!)
    }()
}
