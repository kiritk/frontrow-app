import Foundation

nonisolated enum EventType: String, CaseIterable, Sendable {
    case sports, concert, theater, comedy, landmark, other

    var label: String { rawValue.capitalized }
}

nonisolated enum Sport: String, Sendable {
    case nfl, mlb, nba, soccer, tennis, other
}

nonisolated struct Event: Identifiable, Hashable, Sendable {
    let id: String
    var title: String
    var type: EventType
    var sport: Sport?
    var venue: String
    /// "City, Region, Country"
    var location: String?
    var day: EventDay
    var homeTeam: Team?
    var awayTeam: Team?

    func isUpcoming(on today: EventDay) -> Bool { day >= today }

    /// "Giants at Dodgers" when both teams are known, otherwise the title.
    var displayTitle: String {
        if let homeTeam, let awayTeam { return "\(awayTeam.name) at \(homeTeam.name)" }
        return title
    }

    /// The venue name, or "City, Region" when only a place was saved.
    var venueLine: String {
        if !venue.isEmpty, !venue.contains(",") { return venue }
        let place = location ?? venue
        return place.split(separator: ",").prefix(2)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .joined(separator: ", ")
    }
}
