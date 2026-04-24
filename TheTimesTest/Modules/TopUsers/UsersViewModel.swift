//
//  UsersViewModel.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 16/04/2026.
//


import Foundation

@MainActor
final class UsersViewModel {

    enum State: Equatable {
        case loading
        case loaded([UserCellModel])
        case error(String)
    }

    enum FollowFilter: Int {
        case all
        case followed
        case unfollowed
    }

    private let apiClient: UsersAPIClient
    private let followStore: FollowStoring
    private var allModels: [UserCellModel] = []
    private var searchText: String = ""
    private var filter: FollowFilter = .all

    var onStateChange: ((State) -> Void)?

    init(apiClient: UsersAPIClient, followStore: FollowStoring) {
        self.apiClient = apiClient
        self.followStore = followStore
    }

    func load() async {
        emit(.loading)
        do {
            let users = try await apiClient.fetchTopUsers()
            let followed = followStore.followedIDs()
            allModels = users.map { UserCellModel(user: $0, isFollowed: followed.contains($0.userID)) }
            emitLoaded()
        } catch let error as APIError {
            emit(.error(Self.message(for: error)))
        } catch {
            emit(.error(Self.message(for: .unknown)))
        }
    }

    func toggleFollow(userID: Int) {
        guard let index = allModels.firstIndex(where: { $0.userID == userID }) else { return }
        allModels[index].isFollowed.toggle()
        followStore.setFollowed(allModels[index].isFollowed, id: userID)
        emitLoaded()
    }

    func applySearch(query: String, followFilter: FollowFilter) {
        self.searchText = query
        self.filter = followFilter
        emitLoaded()
    }

    private func visibleModels() -> [UserCellModel] {
        allModels.filter { matchesSearch($0) && matchesFilter($0) }
    }

    private func matchesSearch(_ m: UserCellModel) -> Bool {
        searchText.isEmpty || m.displayName.range(of: searchText, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }

    private func matchesFilter(_ m: UserCellModel) -> Bool {
        switch filter {
        case .all: return true
        case .followed: return m.isFollowed
        case .unfollowed: return !m.isFollowed
        }
    }

    private func emit(_ state: State) {
        onStateChange?(state)
    }

    private func emitLoaded() {
        emit(.loaded(visibleModels()))
    }

    static func message(for error: APIError) -> String {
        switch error {
        case .offline: return "You appear to be offline."
        case .server: return "Something went wrong. Please try again."
        case .decoding: return "Unexpected response from server."
        case .unknown: return "Something went wrong. Please try again."
        }
    }
}

