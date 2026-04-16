//
//  APIError.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 15/04/2026.
//

import Foundation

enum APIError: Error, Equatable {
    case offline
    case server(statusCode: Int)
    case decoding
    case unknown

    static func == (lhs: APIError, rhs: APIError) -> Bool {
        switch (lhs, rhs) {
        case (.offline, .offline), (.decoding, .decoding), (.unknown, .unknown):
            return true
        case let (.server(a), .server(b)):
            return a == b
        default:
            return false
        }
    }
}
