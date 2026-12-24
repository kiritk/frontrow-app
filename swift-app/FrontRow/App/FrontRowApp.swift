import SwiftUI

@main
struct FrontRowApp: App {
    @State private var store = EventStore(events: Self.startingEvents)
    @State private var session = Self.startingSession

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(session)
                // The approved design is light only.
                .preferredColorScheme(.light)
        }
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
