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
    /// Which part of the picture a wide ticket shows, from 0 (top) to 1 (bottom).
    var focus: CGFloat = 0.5
    var teams: [Team] = []
}

let nextShow = Show(id: "next", title: "Lakers vs Celtics", venue: "Crypto.com Arena", date: "January 2, 2027", art: "basketball", focus: 0.45)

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

/// Everything on the white sheet.
struct HomeContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SearchRow()
                .padding(.bottom, 20)

            SectionHeader(title: "Upcoming", count: 3) {
                Button("View all") {}
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(navy)
                    .buttonStyle(.plain)
            }
            TicketCard(show: nextShow, daysLeft: 4)
                .padding(.bottom, 24)

            ForEach(seasons) { season in
                SectionHeader(title: season.title) {
                    Text(season.shows.count == 1 ? "1 event" : "\(season.shows.count) events")
                        .font(.subheadline)
                        .foregroundStyle(quiet)
                }
                VStack(spacing: 10) {
                    ForEach(season.shows) { TicketCard(show: $0) }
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
        .padding(.bottom, 10)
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
            .frame(height: 44)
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
                    .frame(width: 46, height: 44)
                    .background(fill, in: .circle)
            }
            .accessibilityLabel("Filter")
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

/// One event as a wide, short picture ticket. The next event also counts down the days.
struct TicketCard: View {
    static let height: CGFloat = 122
    let show: Show
    var daysLeft: Int?

    var body: some View {
        Artwork(show: show)
            .frame(height: Self.height)
            .overlay {
                // Darker behind the words, clear over the rest of the picture.
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.78), location: 0),
                    .init(color: .black.opacity(0.5), location: 0.42),
                    .init(color: .black.opacity(daysLeft == nil ? 0 : 0.35), location: 0.78),
                    .init(color: .black.opacity(daysLeft == nil ? 0 : 0.6), location: 1),
                ], startPoint: .leading, endPoint: .trailing)
            }
            .overlay(alignment: .bottom) {
                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(show.title).font(.title3.bold())
                        Text(show.venue).font(.footnote.weight(.medium))
                        Text(show.date).font(.footnote.weight(.medium)).opacity(0.85)
                    }
                    .lineLimit(1)
                    Spacer(minLength: 12)
                    if let daysLeft {
                        VStack(alignment: .trailing, spacing: -3) {
                            Text("\(daysLeft)").font(.system(size: 44, weight: .bold)).monospacedDigit()
                            Text(daysLeft == 1 ? "day to go" : "days to go").font(.footnote.weight(.semibold))
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.bottom, 14)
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
                    .font(.system(size: 10.5, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(team.color, in: .circle)
                    .overlay { Circle().strokeBorder(.white, lineWidth: 1.5) }
            }
        }
    }
}
