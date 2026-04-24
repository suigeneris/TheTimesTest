//
//  APIClient.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 15/04/2026.
//


import Foundation

struct Page<Item> {
    let items: [Item]
    let hasMore: Bool
}

protocol UsersAPIClient {
    func fetchTopUsers(page: Int, pageSize: Int) async throws -> Page<User>
}

final class LiveAPIClient: UsersAPIClient {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
    }

    func fetchTopUsers(page: Int, pageSize: Int) async throws -> Page<User> {
        let request = URLRequest(url: Endpoint.topUsers(page: page, pageSize: pageSize).url)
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
            let response = try decoder.decode(UsersResponse.self, from: data)
            return Page(items: response.items, hasMore: response.hasMore)
        } catch {
            throw APIError.decoding
        }
    }
}
