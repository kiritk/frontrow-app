import Foundation

nonisolated struct Team: Hashable, Decodable, Sendable {
    let league: String
    let name: String
    let city: String
    let fullName: String
    let abbreviation: String
    let stadium: String
    let primaryColor: String
    let latitude: Double
    let longitude: Double
}

nonisolated enum TeamDirectory {
    static let all: [Team] = {
        guard let url = Bundle.main.url(forResource: "teams", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let teams = try? JSONDecoder().decode([Team].self, from: data)
        else {
            assertionFailure("teams.json is missing or unreadable")
            return []
        }
        return teams
    }()

    static func team(_ name: String, in league: Sport) -> Team? {
        all.first { $0.league == league.rawValue && $0.name == name }
    }
}
