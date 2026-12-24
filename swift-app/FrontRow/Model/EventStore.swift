import Foundation
import Observation

/// The app's single source of events. Screens read from here and never from the
/// network, so saving to disk and syncing can be added behind it.
@Observable
final class EventStore {
    private(set) var events: [Event]

    init(events: [Event]) {
        self.events = events
    }

    func event(id: Event.ID) -> Event? {
        events.first { $0.id == id }
    }
}
