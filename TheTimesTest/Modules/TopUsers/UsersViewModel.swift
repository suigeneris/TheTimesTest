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
        case loaded([UserCellModel], loadMoreError: String? = nil)
        case error(String)
    }

    private let apiClient: UsersAPIClient
    private let followStore: FollowStoring
    private var allModels: [UserCellModel] = []
    private var currentPage: Int = 0
    private var hasMore: Bool = true
    private var isLoadingNextPage: Bool = false

    var onStateChange: ((State) -> Void)?

    init(apiClient: UsersAPIClient, followStore: FollowStoring) {
        self.apiClient = apiClient
        self.followStore = followStore
    }

    func load() async {
        emit(.loading)
        currentPage = 0
        hasMore = true
        allModels = []
        await fetchPage(currentPage + 1, appending: false)
    }

    func loadNextPage() async {
        guard !isLoadingNextPage, hasMore else { return }
        await fetchPage(currentPage + 1, appending: true)
    }

    private func fetchPage(_ page: Int, appending: Bool) async {
        isLoadingNextPage = true
        defer { isLoadingNextPage = false }

        do {
            let result = try await apiClient.fetchTopUsers(page: page, pageSize: 20)
            let followed = followStore.followedIDs()
            let mapped = result.items.map { UserCellModel(user: $0, isFollowed: followed.contains($0.userID)) }

            if appending {
                allModels.append(contentsOf: mapped)
            } else {
                allModels = mapped
            }
            currentPage = page
            hasMore = result.hasMore
            emit(.loaded(allModels))
        } catch let error as APIError {
             if appending {
                 emit(.loaded(allModels, loadMoreError: Self.message(for: error)))
             } else {
                 emit(.error(Self.message(for: error)))
             }
         } catch {
             if appending {
                 emit(.loaded(allModels, loadMoreError: Self.message(for: .unknown)))
             } else {
                 emit(.error(Self.message(for: .unknown)))
             }
         }
    }

    func toggleFollow(userID: Int) {
        guard let index = allModels.firstIndex(where: { $0.userID == userID }) else { return }
        allModels[index].isFollowed.toggle()
        followStore.setFollowed(allModels[index].isFollowed, id: userID)
        emit(.loaded(allModels))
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
