import SwiftUI

let ink = Color(red: 0.055, green: 0.102, blue: 0.169)
let quiet = Color(red: 0.38, green: 0.42, blue: 0.48)

/// All text is in Host Grotesk except the logo. Sizes follow the reader's text size setting.
/// Apple's own menus keep the system font: SwiftUI gives no way to change it.
extension Font {
    enum HostWeight: String { case regular = "Regular", medium = "Medium", semibold = "SemiBold", bold = "Bold" }

    static func host(_ size: CGFloat, _ weight: HostWeight = .regular, relativeTo style: TextStyle = .body) -> Font {
        .custom("HostGrotesk-" + weight.rawValue, size: size, relativeTo: style)
    }
    static func heading(_ size: CGFloat, relativeTo style: TextStyle) -> Font { host(size, .bold, relativeTo: style) }
    static func subhead(_ weight: HostWeight = .regular) -> Font { host(15, weight, relativeTo: .subheadline) }
    static func small(_ weight: HostWeight = .medium) -> Font { host(13, weight, relativeTo: .footnote) }
}

// MARK: Sample events

struct Team: Hashable {
    let short: String
    let color: Color
}

struct Show: Identifiable, Hashable {
    let id: String
    let title: String
    let venue: String
    let date: String
    let art: String
    /// Which part of the picture a wide ticket shows, from 0 (top) to 1 (bottom).
    var focus: CGFloat = 0.5
    var teams: [Team] = []
    /// Days until the event, or nil once it is over.
    var daysLeft: Int?

    var countdown: String? {
        switch daysLeft {
        case nil: nil
        case 0: "Today"
        case 1: "Tomorrow"
        case let days?: "In \(days) days"
        }
    }
}

let nextShow = Show(id: "next", title: "Lakers vs Celtics", venue: "Crypto.com Arena", date: "January 2, 2027", art: "basketball", focus: 0.45,
                    teams: [Team(short: "BOS", color: Color(red: 0.0, green: 0.42, blue: 0.24)),
                            Team(short: "LAL", color: Color(red: 0.33, green: 0.15, blue: 0.51))], daysLeft: 4)
let otherUpcoming = [
    Show(id: "lionking", title: "The Lion King", venue: "Hollywood Pantages", date: "January 23, 2027", art: "theater2", daysLeft: 25),
    Show(id: "eilish", title: "Billie Eilish", venue: "Kia Forum", date: "March 12, 2027", art: "concert", focus: 0.45, daysLeft: 73),
]

struct Season: Identifiable {
    let title: String
    let shows: [Show]
    var id: String { title }
}

let seasons = [
    Season(title: "Recent", shows: [
        Show(id: "hamilton", title: "Hamilton", venue: "Hollywood Pantages", date: "December 12, 2026", art: "theater", focus: 0.62),
        Show(id: "swift", title: "Taylor Swift", venue: "SoFi Stadium", date: "December 3, 2026", art: "concert", focus: 0.45),
        Show(id: "bears", title: "Bears vs Packers", venue: "Soldier Field", date: "October 18, 2026", art: "football", focus: 0.9,
             teams: [Team(short: "GB", color: Color(red: 0.13, green: 0.30, blue: 0.23)),
                     Team(short: "CHI", color: Color(red: 0.05, green: 0.12, blue: 0.25))]),
    ]),
    Season(title: "2025", shows: [
        Show(id: "dodgers", title: "Dodgers vs Giants", venue: "Dodger Stadium", date: "September 19, 2025", art: "baseball", focus: 0.6,
             teams: [Team(short: "SF", color: Color(red: 0.80, green: 0.27, blue: 0.08)),
                     Team(short: "LAD", color: Color(red: 0.0, green: 0.35, blue: 0.61))]),
        Show(id: "open", title: "US Open", venue: "Arthur Ashe Stadium", date: "September 6, 2025", art: "tennis", focus: 0.82),
        Show(id: "cellar", title: "Stand-up Night", venue: "Comedy Cellar", date: "May 8, 2025", art: "comedy", focus: 0.35),
    ]),
]

// MARK: Page

/// Which events the list shows.
enum Showing: String, CaseIterable, Identifiable {
    case attended = "Attended"
    case upcoming = "Upcoming"
    var id: Self { self }
}

/// Everything on the white sheet: attended events, or the upcoming ones when the filter asks for them.
struct HomeContent: View {
    /// Soonest first.
    let upcoming: [Show]
    @State var showing: Showing = arg("state") == "upcoming" ? .upcoming : .attended

    private var sections: [Season] {
        showing == .attended ? seasons : [Season(title: "Upcoming", shows: upcoming)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SearchRow(showing: $showing.animation(.snappy))
                .padding(.bottom, 20)

            ForEach(sections) { section in
                SectionHeader(title: section.title) {
                    if section.title != "Recent" {
                        Text(section.shows.count == 1 ? "1 event" : "\(section.shows.count) events")
                            .font(.subhead())
                            .foregroundStyle(quiet)
                    }
                }
                VStack(spacing: 10) {
                    ForEach(section.shows) { TicketCard(show: $0) }
                }
                .padding(.bottom, 26)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 100)
        .foregroundStyle(ink)
    }
}

struct SectionHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text(title)
                .font(.heading(23, relativeTo: .title2))
                .accessibilityAddTraits(.isHeader)
            Spacer()
            trailing
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 10)
    }
}

struct SearchRow: View {
    @Binding var showing: Showing
    @State var query = ""
    @State var type = "All types"
    @State var year = "All years"
    private let fill = Color(red: 0.945, green: 0.953, blue: 0.965)

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.system(size: 17, weight: .medium))
                TextField("Search", text: $query, prompt: Text("Search your events").foregroundStyle(quiet))
                    .font(.host(17))
            }
            .foregroundStyle(quiet)
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(fill, in: .capsule)

            Menu {
                Picker("Show", selection: $showing) {
                    ForEach(Showing.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.inline)
                Picker("Type", selection: $type) {
                    ForEach(["All types", "Sports", "Concerts", "Theater", "Comedy"], id: \.self) { Text($0) }
                }
                .pickerStyle(.menu)
                Picker("Year", selection: $year) {
                    ForEach(["All years", "2026", "2025"], id: \.self) { Text($0) }
                }
                .pickerStyle(.menu)
            } label: {
                Image(systemName: "line.3.horizontal.decrease")
                    .font(.system(size: 18, weight: .medium))
                    // Navy while the list is filtered.
                    .foregroundStyle(showing == .attended ? ink : .white)
                    .frame(width: 44, height: 44)
                    .background(showing == .attended ? fill : navy, in: .circle)
            }
            .accessibilityLabel("Filter")
            .accessibilityValue(showing.rawValue)
        }
    }
}

// MARK: Cards

/// A wide paper ticket, perforated along both short sides.
struct TicketShape: Shape {
    func path(in rect: CGRect) -> Path {
        let body = RoundedRectangle(cornerRadius: 6, style: .continuous).path(in: rect)
        let bite: CGFloat = 3.5
        let count = max(1, Int((rect.height - 8) / 11.5))
        let step = rect.height / CGFloat(count)
        var bites = Path()
        for index in 0..<count {
            let y = rect.minY + step * (CGFloat(index) + 0.5) - bite
            for x in [rect.minX, rect.maxX] {
                bites.addEllipse(in: CGRect(x: x - bite, y: y, width: bite * 2, height: bite * 2))
            }
        }
        return body.subtracting(bites)
    }
}

struct Artwork: View {
    let show: Show

    var body: some View {
        GeometryReader { frame in
            let height = max(frame.size.height, frame.size.width / 1.2)
            Image(uiImage: UIImage(named: show.art + ".jpg")!)
                .resizable()
                .frame(width: frame.size.width, height: height)
                .offset(y: -(height - frame.size.height) * show.focus)
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// One event as a wide, short picture ticket.
struct TicketCard: View {
    static let height: CGFloat = 122
    let show: Show

    var body: some View {
        Artwork(show: show)
            .frame(height: Self.height)
            .overlay {
                // Darker behind the words, clear over the rest of the picture.
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.78), location: 0),
                    .init(color: .black.opacity(0.5), location: 0.42),
                    .init(color: .black.opacity(show.daysLeft == nil ? 0 : 0.25), location: 0.78),
                    .init(color: .black.opacity(show.daysLeft == nil ? 0 : 0.5), location: 1),
                ], startPoint: .leading, endPoint: .trailing)
            }
            .overlay(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(show.title).font(.heading(21, relativeTo: .title3))
                    Text(show.venue).font(.small())
                    Text(show.date).font(.small()).opacity(0.85)
                }
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
            }
            .overlay(alignment: .bottomTrailing) {
                if let countdown = show.countdown {
                    Text(countdown)
                        .font(.small(.semibold))
                        .foregroundStyle(.white)
                        .padding(.trailing, 20)
                        .padding(.bottom, 14)
                }
            }
            .overlay(alignment: .topTrailing) {
                TeamMarks(teams: show.teams).padding(.top, 14).padding(.trailing, 18)
            }
            .clipShape(TicketShape())
            .shadow(color: ink.opacity(0.18), radius: 7, y: 4)
    }
}

/// Team colors and initials, because the app has no rights to logos.
struct TeamMarks: View {
    let teams: [Team]

    var body: some View {
        HStack(spacing: -7) {
            ForEach(teams, id: \.short) { team in
                Text(team.short)
                    .font(.custom("HostGrotesk-Bold", fixedSize: 10.5))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(team.color, in: .circle)
                    .overlay { Circle().strokeBorder(.white, lineWidth: 1.5) }
            }
        }
    }
}
