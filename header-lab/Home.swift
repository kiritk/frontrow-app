import SwiftUI

let ink = Color(red: 0.055, green: 0.102, blue: 0.169)
let quiet = Color(red: 0.38, green: 0.42, blue: 0.48)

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
    var focus: Focus = .middle
    var teams: [Team] = []

    enum Focus { case top, middle, bottom }

    var alignment: Alignment {
        switch focus {
        case .top: .top
        case .middle: .center
        case .bottom: .bottom
        }
    }
}

let nextShow = Show(id: "next", title: "Lakers vs Celtics", venue: "Crypto.com Arena", date: "January 2, 2027", art: "basketball")

struct Season: Identifiable {
    let title: String
    let shows: [Show]
    var id: String { title }
}

let seasons = [
    Season(title: "Recent", shows: [
        Show(id: "hamilton", title: "Hamilton", venue: "Hollywood Pantages", date: "December 12, 2026", art: "theater"),
        Show(id: "swift", title: "Taylor Swift", venue: "SoFi Stadium", date: "December 3, 2026", art: "concert"),
        Show(id: "bears", title: "Bears vs Packers", venue: "Soldier Field", date: "October 18, 2026", art: "football",
             teams: [Team(short: "GB", color: Color(red: 0.13, green: 0.30, blue: 0.23)),
                     Team(short: "CHI", color: Color(red: 0.05, green: 0.12, blue: 0.25))]),
    ]),
    Season(title: "2025", shows: [
        Show(id: "dodgers", title: "Dodgers vs Giants", venue: "Dodger Stadium", date: "September 19, 2025", art: "baseball",
             teams: [Team(short: "SF", color: Color(red: 0.80, green: 0.27, blue: 0.08)),
                     Team(short: "LAD", color: Color(red: 0.0, green: 0.35, blue: 0.61))]),
        Show(id: "open", title: "US Open", venue: "Arthur Ashe Stadium", date: "September 6, 2025", art: "tennis"),
        Show(id: "cellar", title: "Stand-up Night", venue: "Comedy Cellar", date: "May 8, 2025", art: "comedy"),
    ]),
]

// MARK: Page

/// Everything on the white sheet.
struct HomeContent: View {
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SearchRow()
                .padding(.bottom, 26)

            SectionHeader(title: "Upcoming", count: 3) {
                Button("View all") {}
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(navy)
                    .buttonStyle(.plain)
            }
            NextUpCard(show: nextShow)
                .padding(.bottom, 32)

            ForEach(seasons) { season in
                SectionHeader(title: season.title) {
                    Text(season.shows.count == 1 ? "1 event" : "\(season.shows.count) events")
                        .font(.subheadline)
                        .foregroundStyle(quiet)
                }
                if compact {
                    VStack(spacing: 0) {
                        ForEach(season.shows) { show in
                            ShowRow(show: show, isLast: show == season.shows.last)
                        }
                    }
                    .padding(.bottom, 24)
                } else {
                    VStack(spacing: 12) {
                        ForEach(season.shows) { TicketCard(show: $0) }
                    }
                    .padding(.bottom, 32)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 18)
        .padding(.bottom, 100)
        .foregroundStyle(ink)
    }
}

struct SectionHeader<Trailing: View>: View {
    let title: String
    var count: Int?
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text(title)
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)
            if let count {
                Text("\(count)").font(.title2).foregroundStyle(quiet)
            }
            Spacer()
            trailing
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 12)
    }
}

struct SearchRow: View {
    @State private var query = ""
    @State private var type = "All types"
    @State private var year = "All years"
    private let fill = Color(red: 0.945, green: 0.953, blue: 0.965)

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").font(.system(size: 17, weight: .medium))
                TextField("Search", text: $query, prompt: Text("Search your events").foregroundStyle(quiet))
            }
            .foregroundStyle(quiet)
            .padding(.horizontal, 14)
            .frame(height: 46)
            .background(fill, in: .capsule)

            Menu {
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
                    .foregroundStyle(ink)
                    .frame(width: 46, height: 46)
                    .background(fill, in: .circle)
            }
            .accessibilityLabel("Filter")
        }
    }
}

// MARK: Cards

/// A ticket torn off along its right edge.
struct TornTicket: Shape {
    var corner: CGFloat = 20

    func path(in rect: CGRect) -> Path {
        let body = UnevenRoundedRectangle(
            topLeadingRadius: corner, bottomLeadingRadius: corner,
            bottomTrailingRadius: 5, topTrailingRadius: 5, style: .continuous
        ).path(in: rect)
        let bite: CGFloat = 4
        let count = max(1, Int((rect.height - 10) / 13))
        let step = rect.height / CGFloat(count)
        var bites = Path()
        for index in 0..<count {
            let y = rect.minY + step * (CGFloat(index) + 0.5)
            bites.addEllipse(in: CGRect(x: rect.maxX - bite, y: y - bite, width: bite * 2, height: bite * 2))
        }
        return body.subtracting(bites)
    }
}

struct Artwork: View {
    let show: Show

    var body: some View {
        Color.clear
            .overlay(alignment: show.alignment) {
                Image(uiImage: UIImage(named: show.art + ".jpg")!)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// The soonest event, with the days left.
struct NextUpCard: View {
    let show: Show

    var body: some View {
        Artwork(show: show)
            .frame(height: 236)
            .overlay {
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.0), location: 0.25),
                    .init(color: .black.opacity(0.45), location: 0.6),
                    .init(color: .black.opacity(0.82), location: 1),
                ], startPoint: .top, endPoint: .bottom)
            }
            .overlay(alignment: .bottom) {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(show.title).font(.title2.bold())
                        Text(show.venue).font(.subheadline)
                        Text(show.date).font(.subheadline).opacity(0.8)
                    }
                    Spacer(minLength: 12)
                    VStack(alignment: .trailing, spacing: -2) {
                        Text("4").font(.system(size: 54, weight: .bold)).monospacedDigit()
                        Text("days to go").font(.subheadline.weight(.medium))
                    }
                    .accessibilityElement(children: .combine)
                }
                .padding(.leading, 18)
                .padding(.trailing, 22)
                .padding(.bottom, 16)
                .foregroundStyle(.white)
            }
            .clipShape(TornTicket(corner: 24))
            .shadow(color: ink.opacity(0.22), radius: 14, y: 8)
    }
}

/// Direction 1: every event is a wide picture ticket.
struct TicketCard: View {
    let show: Show

    var body: some View {
        Artwork(show: show)
            .frame(height: 152)
            .overlay {
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.05), location: 0),
                    .init(color: .black.opacity(0.15), location: 0.4),
                    .init(color: .black.opacity(0.76), location: 1),
                ], startPoint: .top, endPoint: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(show.title).font(.title3.bold())
                    HStack(spacing: 0) {
                        Text(show.venue)
                        Spacer(minLength: 8)
                        Text(show.date)
                    }
                    .font(.footnote.weight(.medium))
                    .opacity(0.9)
                }
                .lineLimit(1)
                .foregroundStyle(.white)
                .padding(.leading, 16)
                .padding(.trailing, 20)
                .padding(.bottom, 14)
            }
            .overlay(alignment: .topTrailing) {
                TeamMarks(teams: show.teams).padding(.top, 12).padding(.trailing, 18)
            }
            .clipShape(TornTicket())
            .shadow(color: ink.opacity(0.14), radius: 8, y: 4)
    }
}

/// Direction 2: a tighter list with a picture beside each event.
struct ShowRow: View {
    let show: Show
    let isLast: Bool

    var body: some View {
        HStack(spacing: 14) {
            Artwork(show: show)
                .frame(width: 104, height: 78)
                .clipShape(TornTicket(corner: 14))
            VStack(alignment: .leading, spacing: 3) {
                Text(show.title).font(.headline)
                Text(show.venue).font(.subheadline)
                Text(show.date).font(.subheadline).foregroundStyle(quiet)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            TeamMarks(teams: show.teams)
        }
        .padding(.vertical, 11)
        .overlay(alignment: .bottom) {
            if !isLast { Divider().padding(.leading, 118) }
        }
    }
}

/// Team colors and initials, because the app has no rights to logos.
struct TeamMarks: View {
    let teams: [Team]

    var body: some View {
        HStack(spacing: -7) {
            ForEach(teams, id: \.short) { team in
                Text(team.short)
                    .font(.system(size: 10.5, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(team.color, in: .circle)
                    .overlay { Circle().strokeBorder(.white, lineWidth: 1.5) }
            }
        }
    }
}
