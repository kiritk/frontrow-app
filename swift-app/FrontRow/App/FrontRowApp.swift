import SwiftUI

@main
struct FrontRowApp: App {
    @State private var store = EventStore(events: Self.startingEvents)

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                // The approved design is light only.
                .preferredColorScheme(.light)
        }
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
