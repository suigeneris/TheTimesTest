//
//  AppDependencies.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 15/04/2026.
//

import Foundation

struct AppDependencies {
    let apiClient: UsersAPIClient
    let followStore: FollowStoring
    let imageLoader: ImageLoading

    static func live() -> AppDependencies {
        AppDependencies(
            apiClient: LiveAPIClient(),
            followStore: FileFollowStore(fileURL: FileFollowStore.defaultURL()),
            imageLoader: LiveImageLoader()
        )
    }
}
