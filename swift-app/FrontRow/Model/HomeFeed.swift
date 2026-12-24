import Foundation

nonisolated struct HomeFilter: Hashable, Sendable {
    var upcomingOnly = false
    var type: EventType?
    var year: Int?

    static let none = HomeFilter()
    var isActive: Bool { self != .none }

    func matches(_ event: Event) -> Bool {
        (type == nil || event.type == type) && (year == nil || event.day.year == year)
    }
}

/// Decides what Home shows, in what order. Holds no interface code, so the
/// rules can be tested on their own.
nonisolated struct HomeFeed: Equatable, Sendable {
    struct Section: Identifiable, Equatable, Sendable {
        let id: String
        let title: String
        var detail: String?
        var showsViewAll = false
        var events: [Event]
    }

    enum Content: Equatable, Sendable {
        case sections([Section])
        case noMatches
    }

    /// True when Home should show the "No upcoming events" ticket.
    let showsUpcomingPlaceholder: Bool
    let content: Content

    init(events: [Event], filter: HomeFilter, today: EventDay) {
        let matches = events.filter(filter.matches)
        let upcoming = Self.upcoming(in: matches, today: today)
        var sections: [Section] = []

        if !upcoming.isEmpty {
            // Home teases only the soonest event. "View all" opens the rest.
            sections.append(Section(
                id: "upcoming",
                title: "Upcoming (\(upcoming.count))",
                showsViewAll: !filter.upcomingOnly,
                events: filter.upcomingOnly ? upcoming : [upcoming[0]]
            ))
        }

        if !filter.upcomingOnly {
            let past = Dictionary(
                grouping: matches.filter { !$0.isUpcoming(on: today) },
                by: \.day.year
            )
            for year in past.keys.sorted(by: >) {
                let events = past[year, default: []].sorted { ($0.day, $0.id) > ($1.day, $1.id) }
                let isThisYear = year == today.year
                sections.append(Section(
                    id: "year-\(year)",
                    title: isThisYear ? "Recent" : String(year),
                    detail: isThisYear ? nil : Self.countText(events.count),
                    events: events
                ))
            }
        }

        showsUpcomingPlaceholder = upcoming.isEmpty && !filter.isActive
        content = sections.isEmpty && !showsUpcomingPlaceholder ? .noMatches : .sections(sections)
    }

    static func upcoming(in events: [Event], today: EventDay) -> [Event] {
        events.filter { $0.isUpcoming(on: today) }.sorted { ($0.day, $0.id) < ($1.day, $1.id) }
    }

    static func countText(_ count: Int) -> String {
        count == 1 ? "1 event" : "\(count) events"
    }
}
