import SwiftUI

/// Starts the app through UIKit rather than SwiftUI's `App`, because SwiftUI
/// can't show light status bar text on a screen that is otherwise light mode.
@main
final class FrontRowApp: UIResponder, UIApplicationDelegate {
    func application(
        _ application: UIApplication, configurationForConnecting session: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    // Shared, so two windows on iPad show the same events.
    private static let store = EventStore(events: startingEvents)
    private static let session = startingSession

    func scene(
        _ scene: UIScene, willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let scene = scene as? UIWindowScene else { return }
        let statusBar = StatusBar()
        let root = RootView()
            .environment(Self.store)
            .environment(Self.session)
            .environment(statusBar)
        let window = UIWindow(windowScene: scene)
        // The approved design is light only.
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = RootController(rootView: root, statusBar: statusBar)
        window.makeKeyAndVisible()
        self.window = window
    }

    private static var startingSession: Session {
        #if DEBUG
        // Lets the interface tests open Profile as someone with an account.
        if ProcessInfo.processInfo.arguments.contains("-signedIn") {
            return Session(user: .member(name: "Kirit"))
        }
        #endif
        return Session()
    }

    private static var startingEvents: [Event] {
        let today = EventDay(.now)
        #if DEBUG
        // Lets the interface tests open the "No upcoming events" state.
        if ProcessInfo.processInfo.arguments.contains("-noUpcomingEvents") {
            return SampleEvents.past(today: today)
        }
        #endif
        return SampleEvents.all(today: today)
    }
}
