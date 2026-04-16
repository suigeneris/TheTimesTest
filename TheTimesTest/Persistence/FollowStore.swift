//
//  FollowStore.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 15/04/2026.
//

import Foundation

protocol FollowStoring {
    func followedIDs() -> Set<Int>
    func setFollowed(_ isFollowed: Bool, id: Int)
}

final class FileFollowStore: FollowStoring {
    private let fileURL: URL
    private var cache: Set<Int>?

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    func followedIDs() -> Set<Int> {
        if let cache { return cache }
        let ids = Self.read(from: fileURL)
        cache = ids
        return ids
    }

    func setFollowed(_ isFollowed: Bool, id: Int) {
        var ids = cache ?? Self.read(from: fileURL)
        if isFollowed { ids.insert(id) } else { ids.remove(id) }
        cache = ids
        Self.write(ids, to: fileURL)
    }

    private static func read(from url: URL) -> Set<Int> {
        guard let data = try? Data(contentsOf: url) else { return [] }
        let array = (try? JSONDecoder().decode([Int].self, from: data)) ?? []
        return Set(array)
    }

    private static func write(_ ids: Set<Int>, to url: URL) {
        let array = Array(ids).sorted()
        do {
            let data = try JSONEncoder().encode(array)
            try data.write(to: url, options: .atomic)
        } catch {
            NSLog("FileFollowStore write failed: \(error)")
        }
    }
}

extension FileFollowStore {
    static func defaultURL(fileManager: FileManager = .default) -> URL {
        let dir = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
        return dir.appendingPathComponent("followed.json")
    }
}
