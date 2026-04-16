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

    private let apiClient: UsersAPIClient
    private let followStore: FollowStoring
    private var models: [UserCellModel] = []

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
            models = users.map { UserCellModel(user: $0, isFollowed: followed.contains($0.userID)) }
            emit(.loaded(models))
        } catch let error as APIError {
            emit(.error(Self.message(for: error)))
        } catch {
            emit(.error(Self.message(for: .unknown)))
        }
    }

    func toggleFollow(userID: Int) {
        guard let index = models.firstIndex(where: { $0.userID == userID }) else { return }
        models[index].isFollowed.toggle()
        followStore.setFollowed(models[index].isFollowed, id: userID)
        emit(.loaded(models))
    }

    private func emit(_ state: State) {
        onStateChange?(state)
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

