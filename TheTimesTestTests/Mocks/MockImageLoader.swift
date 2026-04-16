//
//  MockImageLoader.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//

import UIKit
@testable import TheTimesTest

final class MockImageLoader: ImageLoading {
    var result: Result<UIImage, Error> = .success(UIImage())
    func image(for url: URL) async throws -> UIImage { try result.get() }
}

