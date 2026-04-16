//
//  APIClient.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 15/04/2026.
//


import Foundation

protocol UsersAPIClient {
    func fetchTopUsers() async throws -> [User]
}

final class LiveAPIClient: UsersAPIClient {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }

    func fetchTopUsers() async throws -> [User] {
        let request = URLRequest(url: Endpoint.topUsers.url)
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotFindHost, .cannotConnectToHost:
                throw APIError.offline
            default:
                throw APIError.unknown
            }
        } catch {
            throw APIError.unknown
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.unknown
        }
        guard (200..<300).contains(http.statusCode) else {
            throw APIError.server(statusCode: http.statusCode)
        }

        do {
            return try decoder.decode(UsersResponse.self, from: data).items
        } catch {
            throw APIError.decoding
        }
    }
}
