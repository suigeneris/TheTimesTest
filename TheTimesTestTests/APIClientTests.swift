//
//  APIClientTests.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//


import XCTest
@testable import TheTimesTest

final class APIClientTests: XCTestCase {

    var session: URLSession!
    var sut: LiveAPIClient!

    override func setUp() {
        super.setUp()
        session = .stubbed()
        sut = LiveAPIClient(session: session)
    }

    override func tearDown() {
        URLProtocolStub.reset()
        session = nil
        sut = nil
        super.tearDown()
    }

    func test_fetchTopUsers_decodesValidResponse() async throws {
        let data = try fixture("sample_users")
        URLProtocolStub.stub = .init(
            data: data,
            response: HTTPURLResponse(url: Endpoint.topUsers().url, statusCode: 200, httpVersion: nil, headerFields: nil),
            error: nil
        )
        let users = try await sut.fetchTopUsers(page: 1, pageSize: 20).items
        XCTAssertEqual(users.count, 2)
        XCTAssertEqual(users.first?.displayName, "Jon Skeet")
    }

    func test_fetchTopUsers_mapsURLErrorToOffline() async {
        URLProtocolStub.stub = .init(data: nil, response: nil, error: URLError(.notConnectedToInternet))
        await assertThrows(APIError.offline) { _ = try await self.sut.fetchTopUsers(page: 1, pageSize: 20) }
    }

    func test_fetchTopUsers_maps500ToServer() async {
        URLProtocolStub.stub = .init(
            data: Data(),
            response: HTTPURLResponse(url: Endpoint.topUsers().url, statusCode: 500, httpVersion: nil, headerFields: nil),
            error: nil
        )
        await assertThrows(APIError.server(statusCode: 500)) { _ = try await self.sut.fetchTopUsers(page: 1, pageSize: 20) }
    }

    func test_fetchTopUsers_mapsMalformedJSONToDecoding() async {
        URLProtocolStub.stub = .init(
            data: Data("{not json".utf8),
            response: HTTPURLResponse(url: Endpoint.topUsers().url, statusCode: 200, httpVersion: nil, headerFields: nil),
            error: nil
        )
        await assertThrows(APIError.decoding) { _ = try await self.sut.fetchTopUsers(page: 1, pageSize: 20) }
    }

    func test_fetchTopUsers_buildsCorrectURL() throws {
        let url = Endpoint.topUsers().url
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        let items = Dictionary(uniqueKeysWithValues: components.queryItems!.map { ($0.name, $0.value) })
        XCTAssertEqual(items["page"], "1")
        XCTAssertEqual(items["pagesize"], "20")
        XCTAssertEqual(items["order"], "desc")
        XCTAssertEqual(items["sort"], "reputation")
        XCTAssertEqual(items["site"], "stackoverflow")
        XCTAssertEqual(components.host, "api.stackexchange.com")
        XCTAssertEqual(components.path, "/2.2/users")
    }

    private func fixture(_ name: String) throws -> Data {
        let url = try XCTUnwrap(Bundle(for: Self.self).url(forResource: name, withExtension: "json"))
        return try Data(contentsOf: url)
    }

    private func assertThrows<T>(_ expected: APIError,
                                 _ block: () async throws -> T,
                                 file: StaticString = #filePath,
                                 line: UInt = #line) async {
        do {
            _ = try await block()
            XCTFail("Expected throw \(expected)", file: file, line: line)
        } catch let error as APIError {
            XCTAssertEqual(error, expected, file: file, line: line)
        } catch {
            XCTFail("Expected APIError, got \(error)", file: file, line: line)
        }
    }
}
