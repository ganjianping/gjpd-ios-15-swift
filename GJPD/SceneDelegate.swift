//
//  SceneDelegate.swift
//  GJPD
//
//  Created by Gan Jianping on 4/3/26.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = SplashViewController()
        self.window = window
        window.makeKeyAndVisible()

        // Handle URL if app was launched via deep link (cold start)
        if let url = connectionOptions.urlContexts.first?.url {
            handleDeepLink(url)
        }
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        // Handle URL when app is already running (warm start)
        guard let url = URLContexts.first?.url else { return }
        handleDeepLink(url)
    }

    // MARK: - Deep Linking

    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "gjpd" else { return }

        // Wait briefly for the navigation stack to be ready after splash
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.navigateToDeepLink(url)
        }
    }

    private func navigateToDeepLink(_ url: URL) {
        guard url.host == "deviceinfo" else { return }

        // Find the top navigation controller
        guard let nav = findNavigationController() else { return }

        // Push DeviceInfoViewController if not already showing
        if !(nav.topViewController is DeviceInfoViewController) {
            let deviceInfoVC = DeviceInfoViewController()
            nav.pushViewController(deviceInfoVC, animated: true)
        }
    }

    private func findNavigationController() -> UINavigationController? {
        guard let root = window?.rootViewController else { return nil }
        if let nav = root as? UINavigationController {
            return nav
        }
        // Check presented controllers
        var current = root
        while let presented = current.presentedViewController {
            if let nav = presented as? UINavigationController {
                return nav
            }
            current = presented
        }
        return nil
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

