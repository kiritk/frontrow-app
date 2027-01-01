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

/// Long names, to check the ticket layout.
let longNames = [Season(title: "Recent", shows: [
    Show(id: "l1", title: "New York Yankees vs Los Angeles Dodgers", venue: "Dodger Stadium", date: "September 19, 2026", art: "baseball", focus: 0.6,
         teams: [Team(short: "NYY", color: Color(red: 0.05, green: 0.14, blue: 0.30)),
                 Team(short: "LAD", color: Color(red: 0.0, green: 0.35, blue: 0.61))]),
    Show(id: "l2", title: "Harry Potter and the Cursed Child", venue: "Hollywood Pantages Theatre", date: "September 6, 2026", art: "theater", focus: 0.62),
    Show(id: "l3", title: "Los Angeles Philharmonic", venue: "Walt Disney Concert Hall", date: "May 8, 2026", art: "theater2"),
    Show(id: "l4", title: "Red Hot Chili Peppers with special guests", venue: "Mercedes-Benz Stadium, Atlanta", date: "November 30, 2026", art: "concert", focus: 0.45, daysLeft: 13),
])]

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
    /// Attended events added in this session, newest first.
    var added: [Show] = []
    @State var showing: Showing = arg("state") == "upcoming" ? .upcoming : .attended

    private var sections: [Season] {
        if showing == .upcoming { return [Season(title: "Upcoming", shows: upcoming)] }
        if arg("variant") == "long" { return longNames }
        return [Season(title: "Recent", shows: added + seasons[0].shows)] + seasons.dropFirst()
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

/// Where the stub starts, as a share of the ticket's width.
let stubLine: CGFloat = 0.88

/// A wide paper ticket: rounded at the left, torn along the right edge, with a notch above and below the stub line.
struct TicketShape: Shape {
    static let notch: CGFloat = 5.5

    func path(in rect: CGRect) -> Path {
        let body = UnevenRoundedRectangle(topLeadingRadius: 10, bottomLeadingRadius: 10, style: .continuous).path(in: rect)
        var cuts = Path()
        func cut(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) {
            cuts.addEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
        }
        let stub = rect.minX + rect.width * stubLine
        cut(stub, rect.minY - 1, Self.notch)
        cut(stub, rect.maxY + 1, Self.notch)
        let count = max(1, Int((rect.height / 17.4).rounded()))
        let step = rect.height / CGFloat(count)
        for index in 0..<count {
            cut(rect.maxX + 1, rect.minY + step * (CGFloat(index) + 0.5), 5.5)
        }
        return body.subtracting(cuts)
    }
}

/// The dotted line between the two notches.
struct StubLine: Shape {
    func path(in rect: CGRect) -> Path {
        var line = Path()
        let x = rect.minX + rect.width * stubLine
        line.move(to: CGPoint(x: x, y: rect.minY + TicketShape.notch + 2))
        line.addLine(to: CGPoint(x: x, y: rect.maxY - TicketShape.notch - 2))
        return line
    }
}

struct Artwork: View {
    let show: Show

    var body: some View {
        GeometryReader { frame in
            let height = max(frame.size.height, frame.size.width / 1.2)
            if let image = UIImage(named: show.art + ".jpg") {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: frame.size.width, height: height)
                    .offset(y: -(height - frame.size.height) * show.focus)
            } else {
                // Soccer and "other" have no picture yet.
                HeaderBackground()
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// One event as a wide, short picture ticket. The stub at the right stays empty.
struct TicketCard: View {
    @ScaledMetric(relativeTo: .caption) private var height: CGFloat = 122
    let show: Show

    init(show: Show) { self.show = show }

    var body: some View {
        Artwork(show: show)
            .frame(height: height)
            .overlay {
                // Darkest at the bottom, where the small text is.
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.2), location: 0),
                    .init(color: .black.opacity(0.45), location: 0.45),
                    .init(color: .black.opacity(0.85), location: 0.85),
                    .init(color: .black.opacity(0.9), location: 1),
                ], startPoint: .top, endPoint: .bottom)
            }
            .overlay {
                LinearGradient(colors: [.black.opacity(0.4), .clear], startPoint: .leading, endPoint: .init(x: 0.75, y: 0.5))
            }
            .overlay {
                GeometryReader { ticket in
                    words(width: ticket.size.width)
                        .frame(width: ticket.size.width * stubLine, height: ticket.size.height, alignment: .bottomLeading)
                        .overlay(alignment: .topTrailing) {
                            TeamMarks(teams: show.teams).padding(.top, 10).padding(.trailing, 12)
                        }
                }
            }
            .overlay {
                StubLine().stroke(.white, style: StrokeStyle(lineWidth: 2, dash: [4.6, 4]))
            }
            .clipShape(TicketShape())
            .shadow(color: ink.opacity(0.18), radius: 7, y: 4)
            .accessibilityElement(children: .combine)
    }

    private func words(width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let countdown = show.countdown {
                Text(countdown).font(.host(12, .semibold, relativeTo: .caption)).lineLimit(1)
            }
            // Long names step down in size, then use two lines.
            ViewThatFits(in: .horizontal) {
                Text(show.title).font(.heading(32, relativeTo: .title)).lineLimit(1)
                Text(show.title).font(.heading(26, relativeTo: .title)).lineLimit(1)
                Text(show.title).font(.heading(19, relativeTo: .title3)).lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .padding(.trailing, show.teams.isEmpty ? 0 : 56)
            }
            .padding(.trailing, 12)
            .padding(.bottom, 7)

            HStack(alignment: .top, spacing: 0) {
                field("Date", show.date).frame(width: width * 0.446 - 12, alignment: .leading)
                field("Location", show.venue).padding(.trailing, 10)
            }
        }
        .foregroundStyle(.white)
        .padding(.leading, 12)
        .padding(.bottom, 13)
    }

    private func field(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label).font(.host(12, relativeTo: .caption)).foregroundStyle(.white.opacity(0.65))
            Text(value).font(.host(12, .medium, relativeTo: .caption)).minimumScaleFactor(0.85)
        }
        .lineLimit(1)
    }
}

/// Team colors and initials, because the app has no rights to logos.
struct TeamMarks: View {
    let teams: [Team]

    var body: some View {
        HStack(spacing: -7) {
            ForEach(teams, id: \.short) { team in
                Text(team.short)
                    .font(.custom("HostGrotesk-Bold", fixedSize: 9.5))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(team.color, in: .circle)
                    .overlay { Circle().strokeBorder(.white, lineWidth: 1.5) }
            }
        }
    }
}
