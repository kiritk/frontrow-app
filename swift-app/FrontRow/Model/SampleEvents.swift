import Foundation

/// Stand-in events until saving and sync are built. Upcoming dates are relative
/// to today so the Upcoming section always has something to show.
enum SampleEvents {
    static func all(today: EventDay) -> [Event] {
        upcoming(today: today) + past(today: today)
    }

    static func upcoming(today: EventDay) -> [Event] {
        [
            Event(id: "lakers", title: "Lakers vs Celtics", type: .sports, sport: .nba,
                  venue: "Crypto.com Arena", location: "Los Angeles, California, United States",
                  day: today.adding(days: 4)),
            Event(id: "wicked", title: "Wicked", type: .theater,
                  venue: "Gershwin Theatre", location: "New York, New York, United States",
                  day: today.adding(days: 23)),
            game(id: "bears", league: .nfl, away: "Packers", home: "Bears",
                 location: "Chicago, Illinois, United States", day: today.adding(days: 41)),
        ]
    }

    static func past(today: EventDay) -> [Event] {
        let last = today.year - 1
        return [
            // Close enough to today to land in "Recent" for most of the year.
            Event(id: "hamilton", title: "Hamilton", type: .theater,
                  venue: "Hollywood Pantages", location: "Los Angeles, California, United States",
                  day: today.adding(days: -12)),
            Event(id: "swift", title: "Taylor Swift", type: .concert,
                  venue: "SoFi Stadium", location: "Inglewood, California, United States",
                  day: today.adding(days: -21)),
            game(id: "dodgers", league: .mlb, away: "Giants", home: "Dodgers",
                 location: "Los Angeles, California, United States",
                 day: EventDay(year: last, month: 9, day: 19)),
            Event(id: "comedy", title: "Comedy Night", type: .comedy,
                  venue: "Comedy Cellar", location: "New York, New York, United States",
                  day: EventDay(year: last, month: 5, day: 8)),
            Event(id: "tennis", title: "Center Court Finals", type: .sports, sport: .tennis,
                  venue: "Indian Wells Tennis Garden", location: "Indian Wells, California, United States",
                  day: EventDay(year: last, month: 3, day: 15)),
            Event(id: "bridge", title: "Golden Gate Bridge", type: .landmark,
                  venue: "San Francisco, California, United States",
                  location: "San Francisco, California, United States",
                  day: EventDay(year: last - 1, month: 8, day: 2)),
        ]
    }

    private static func game(
        id: String, league: Sport, away: String, home: String, location: String, day: EventDay
    ) -> Event {
        let homeTeam = TeamDirectory.team(home, in: league)
        return Event(id: id, title: "\(home) vs \(away)", type: .sports, sport: league,
                     venue: homeTeam?.stadium ?? "", location: location, day: day,
                     homeTeam: homeTeam, awayTeam: TeamDirectory.team(away, in: league))
    }
}
