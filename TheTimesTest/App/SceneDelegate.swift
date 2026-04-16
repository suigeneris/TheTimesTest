//
//  SceneDelegate.swift
//  TheTimesTest
//
//  Created by Jonathan Aguele on 15/04/2026.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let deps = AppDependencies.live()
        let viewModel = UsersViewModel(apiClient: deps.apiClient, followStore: deps.followStore)
        let root = UsersViewController(viewModel: viewModel, imageLoader: deps.imageLoader)
        let nav = UINavigationController(rootViewController: root)

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = nav
        window.makeKeyAndVisible()
        self.window = window
    }
}
