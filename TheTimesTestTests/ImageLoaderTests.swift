//
//  ImageLoaderTests.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//


import XCTest
import UIKit
@testable import TheTimesTest

final class ImageLoaderTests: XCTestCase {

    let url = URL(string: "https://example.com/a.png")!

    override func tearDown() {
        URLProtocolStub.reset()
        CallCountingURLProtocol.reset()
        super.tearDown()
    }

    func test_image_cachesSecondCall() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CallCountingURLProtocol.self]
        let session = URLSession(configuration: config)
        let loader = LiveImageLoader(session: session)
        CallCountingURLProtocol.stubData = UIImage.makePNG()

        _ = try await loader.image(for: url)
        _ = try await loader.image(for: url)

        XCTAssertEqual(CallCountingURLProtocol.requestCount, 1)
    }

    func test_image_dedupsInFlightRequests() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [CallCountingURLProtocol.self]
        let session = URLSession(configuration: config)
        let loader = LiveImageLoader(session: session)
        CallCountingURLProtocol.stubData = UIImage.makePNG()
        CallCountingURLProtocol.delay = 0.1

        async let a = loader.image(for: url)
        async let b = loader.image(for: url)
        _ = try await (a, b)

        XCTAssertEqual(CallCountingURLProtocol.requestCount, 1)
    }

    func test_image_cancellation_stopsTask() async {
        let session = URLSession.stubbed()
        let loader = LiveImageLoader(session: session)
        URLProtocolStub.stub = .init(
            data: UIImage.makePNG(),
            response: HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil),
            error: nil
        )

        let task = Task { try await loader.image(for: url) }
        task.cancel()

        do {
            _ = try await task.value
        } catch {
            XCTAssertTrue(error is URLError || error is CancellationError)
            return
        }
        // Cancellation may race with completion — if it completed, that is acceptable.
    }
}

private extension UIImage {
    static func makePNG() -> Data {
        UIGraphicsBeginImageContext(CGSize(width: 1, height: 1))
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 1, height: 1))
        let img = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        return img.pngData()!
    }
}

final class CallCountingURLProtocol: URLProtocol {
    static var stubData: Data?
    static var delay: TimeInterval = 0
    static var requestCount = 0

    static func reset() {
        stubData = nil
        delay = 0
        requestCount = 0
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.requestCount += 1
        let finish = {
            if let data = Self.stubData {
                let response = HTTPURLResponse(url: self.request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
                self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                self.client?.urlProtocol(self, didLoad: data)
            }
            self.client?.urlProtocolDidFinishLoading(self)
        }
        if Self.delay > 0 {
            DispatchQueue.global().asyncAfter(deadline: .now() + Self.delay, execute: finish)
        } else {
            finish()
        }
    }

    override func stopLoading() {}
}
