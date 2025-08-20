//
//  SceneDelegate.swift
//  RickAndMorty
//
//  Created by Dhalcir Anaya Vences on 20/08/25.
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    // Composition root: armamos las dependencias aquí
    private lazy var remoteDataSource = RemoteDataSource()
    private lazy var repository: CharactersRepository = CharactersRepositoryImpl(remote: remoteDataSource)
    private lazy var fetchCharacterUseCase = FetchCharacterUseCase(repository: repository)

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let searchVM = SearchViewModel(fetchCharacter: fetchCharacterUseCase)
        let root = SearchViewController(viewModel: searchVM)
        root.title = ""

        let nav = UINavigationController(rootViewController: root)
        nav.navigationBar.prefersLargeTitles = true

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = nav
        window.makeKeyAndVisible()
        self.window = window
    }
}
