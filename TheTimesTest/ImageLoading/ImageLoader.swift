//
//  ImageLoader.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//

import UIKit

protocol ImageLoading {
    func image(for url: URL) async throws -> UIImage
}

actor LiveImageLoader: ImageLoading {
    private let session: URLSession
    private let cache: NSCache<NSURL, UIImage>
    private var inFlight: [URL: Task<UIImage, Error>] = [:]

    init(session: URLSession = .shared, cache: NSCache<NSURL, UIImage> = NSCache()) {
        self.session = session
        self.cache = cache
    }

    func image(for url: URL) async throws -> UIImage {
        if let cached = cache.object(forKey: url as NSURL) {
            return cached
        }
        if let existing = inFlight[url] {
            return try await existing.value
        }
        let task = Task<UIImage, Error> { [session, cache] in
            let (data, _) = try await session.data(from: url)
            guard let image = UIImage(data: data) else {
                throw URLError(.cannotDecodeContentData)
            }
            cache.setObject(image, forKey: url as NSURL)
            return image
        }
        inFlight[url] = task
        defer { inFlight[url] = nil }
        return try await task.value
    }
}
