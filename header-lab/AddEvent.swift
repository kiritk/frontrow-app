import MapKit
import PhotosUI
import SwiftUI

// The Add Event sheet: the published app's form, field for field, in native controls and the darker blues.

// MARK: Choices

struct Choice: Identifiable, Hashable {
    let id: String
    let label: String
    let icon: String
}

let eventTypes = [
    Choice(id: "sports", label: "Sports", icon: "trophy"),
    Choice(id: "concert", label: "Concerts", icon: "music.note"),
    Choice(id: "theater", label: "Theater", icon: "theatermasks"),
    Choice(id: "comedy", label: "Comedy", icon: "music.mic"),
    Choice(id: "landmark", label: "Landmarks", icon: "mappin"),
    Choice(id: "other", label: "Other", icon: "ellipsis"),
]
let sportTypes = [
    Choice(id: "nfl", label: "NFL", icon: "football"),
    Choice(id: "mlb", label: "MLB", icon: "baseball"),
    Choice(id: "nba", label: "NBA", icon: "basketball"),
    Choice(id: "soccer", label: "Soccer", icon: "soccerball"),
    Choice(id: "tennis", label: "Tennis", icon: "tennisball"),
    Choice(id: "other", label: "Other", icon: "medal"),
]
let theaterTypes = [
    Choice(id: "play", label: "Play", icon: "theatermasks"),
    Choice(id: "musical", label: "Musical", icon: "music.note"),
    Choice(id: "movie", label: "Movie", icon: "film"),
]

// MARK: Draft

struct EventDraft {
    var type: Choice?
    var sport: Choice?
    var theater: Choice?
    var home: TeamInfo?
    var away: TeamInfo?
    var homeQuery = ""
    var awayQuery = ""
    var name = ""
    var place = ""
    /// Set once a city is picked from the list; typing again clears it.
    var city: String?
    var date: Date?
    var photos: [UIImage] = []

    var hasTeams: Bool { sport?.id == "nfl" || sport?.id == "mlb" }
    var teams: [TeamInfo] { sport?.id == "nfl" ? nflTeams : mlbTeams }

    /// The fields below the choices open up once the choices are made.
    var unlocked: Bool {
        switch type?.id {
        case nil: false
        case "sports": hasTeams ? home != nil && away != nil : sport != nil
        case "theater": theater != nil
        default: true
        }
    }

    var complete: Bool {
        guard unlocked, date != nil else { return false }
        return hasTeams || (!name.isEmpty && city != nil)
    }

    var title: String {
        if hasTeams, let home, let away { return "\(home.name) vs \(away.name)" }
        return name
    }

    var namePrompt: String {
        switch (type?.id, sport?.id ?? theater?.id) {
        case ("sports", "nfl"): "49ers vs Chiefs..."
        case ("sports", "mlb"): "Yankees vs Red Sox..."
        case ("sports", "nba"): "Warriors vs Celtics..."
        case ("sports", "soccer"): "Real Madrid vs Barcelona..."
        case ("sports", "tennis"): "Alcaraz vs Djokovic..."
        case ("sports", "other"): "2026 Winter Olympics..."
        case ("sports", _): "Team vs Team..."
        case ("theater", "play"): "What was the play?"
        case ("theater", "musical"): "What was the musical?"
        case ("theater", "movie"): "What movie was it?"
        case ("theater", _): "What was the show?"
        case ("concert", _): "Who did you see?"
        case ("comedy", _): "Who was the comedian?"
        case ("landmark", _): "What was the landmark?"
        default: "What was the experience?"
        }
    }

    /// The ticket this draft becomes on Home.
    var show: Show {
        let day = date ?? .now
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: .now), to: calendar.startOfDay(for: day)).day ?? 0
        let art = switch (type?.id, sport?.id) {
        case ("sports", "nfl"): "football"
        case ("sports", "mlb"): "baseball"
        case ("sports", "nba"): "basketball"
        case ("sports", "tennis"): "tennis"
        case ("sports", _), ("other", _): ""
        default: type?.id ?? ""
        }
        let marks = hasTeams ? [home, away].compactMap { $0 }.map { Team(short: $0.short, color: Color(hex: $0.color)) } : []
        let venue = hasTeams ? home?.stadium ?? "" : (city ?? "").split(separator: ", ").prefix(2).joined(separator: ", ")
        return Show(id: UUID().uuidString, title: title, venue: venue, date: longDate(day), art: art, teams: marks, daysLeft: days >= 0 ? days : nil)
    }
}

func longDate(_ date: Date) -> String {
    date.formatted(Date.FormatStyle(locale: Locale(identifier: "en_US")).month(.wide).day().year())
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

/// City suggestions from Apple Maps.
final class CitySearch: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published var results: [String] = []
    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = .address
        completer.addressFilter = MKAddressFilter(including: .locality)
    }

    func search(_ text: String) {
        guard text.count >= 2 else { results = []; return }
        completer.queryFragment = text
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        results = completer.results.prefix(5).map { $0.subtitle.isEmpty ? $0.title : "\($0.title), \($0.subtitle)" }
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) { results = [] }
}

// MARK: Sheet

private let page = Color(hex: 0xF3F6FA)
private let faint = Color(hex: 0x6A7686)
private let edge = Color(hex: 0xDCE3EC)

struct AddEventSheet: View {
    enum Field { case home, away, name, place }

    let onCreate: (Show) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var draft: EventDraft
    @State private var typeOpen: Bool
    @State private var sportOpen: Bool
    @State private var theaterOpen: Bool
    @State private var teamsOpen: Bool
    @State private var pickingDate: Bool
    @State private var picked: [PhotosPickerItem] = []
    @StateObject private var cities = CitySearch()
    @FocusState private var focus: Field?
    /// Shows a field's suggestions in screenshots, where there is no keyboard.
    private let shownField: Field?

    init(demo: AddEventDemo = AddEventDemo(), onCreate: @escaping (Show) -> Void) {
        self.onCreate = onCreate
        _draft = State(initialValue: demo.draft)
        _typeOpen = State(initialValue: demo.draft.type == nil)
        _sportOpen = State(initialValue: demo.draft.sport == nil)
        _theaterOpen = State(initialValue: demo.draft.theater == nil)
        _teamsOpen = State(initialValue: demo.draft.home == nil || demo.draft.away == nil)
        _pickingDate = State(initialValue: demo.pickingDate)
        shownField = demo.field
    }

    private var active: Field? { focus ?? shownField }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    choices
                    fields
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .clipped()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if active == nil { createBar }
            }
            .background(alignment: .top) { SheetBackground().ignoresSafeArea() }
            .toolbarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Text("Cancel").font(.host(16, .medium)).foregroundStyle(.white)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("New Event").font(.heading(19, relativeTo: .headline)).foregroundStyle(.white)
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
        .overlay { if pickingDate { calendar } }
        .tint(navy)
        .presentationDragIndicator(.hidden)
        .onChange(of: picked) { _, items in Task { await load(items) } }
        .sensoryFeedback(.impact(weight: .light), trigger: draft.type)
        .sensoryFeedback(.impact(weight: .light), trigger: draft.sport)
        .sensoryFeedback(.impact(weight: .light), trigger: draft.theater)
    }

    // MARK: Choices

    @ViewBuilder private var choices: some View {
        ChoiceCard(title: "Select an Event type", options: eventTypes, selection: draft.type, open: $typeOpen) { choice in
            guard choice != draft.type else { return }
            // A new type starts the form over.
            draft = EventDraft(type: choice)
            sportOpen = true
            theaterOpen = true
            teamsOpen = true
        }
        if draft.type?.id == "sports" {
            ChoiceCard(title: "Select a Sport", options: sportTypes, selection: draft.sport, open: $sportOpen) { choice in
                guard choice != draft.sport else { return }
                draft = EventDraft(type: draft.type, sport: choice)
                teamsOpen = true
            }
        }
        if draft.type?.id == "theater" {
            ChoiceCard(title: "What kind of show?", options: theaterTypes, selection: draft.theater, open: $theaterOpen) { choice in
                draft.theater = choice
            }
        }
        if draft.hasTeams { teamCard }
    }

    private var teamCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardHeader(title: "Select the Teams", enabled: draft.home != nil && draft.away != nil, open: $teamsOpen) {
                Text(draft.title).font(.subhead(.semibold)).foregroundStyle(Color(hex: 0x2F6BB5)).lineLimit(1)
            }
            if teamsOpen {
                HStack(alignment: .bottom, spacing: 8) {
                    teamField("Home Team", .home, query: homeQuery)
                    Text("vs").font(.host(17, .bold)).foregroundStyle(navy).padding(.bottom, 11)
                    teamField("Away Team", .away, query: awayQuery)
                }
                if active == .home, draft.home == nil {
                    Suggestions(items: matches(draft.homeQuery, excluding: draft.away).map(\.fullName)) { pick($0, home: true) }
                }
                if active == .away, draft.away == nil {
                    Suggestions(items: matches(draft.awayQuery, excluding: draft.home).map(\.fullName)) { pick($0, home: false) }
                }
            }
        }
        .modifier(CardStyle())
    }

    private func teamField(_ label: String, _ field: Field, query: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.subhead(.semibold)).foregroundStyle(navy)
            TextField(label, text: query, prompt: Text("Search teams..").foregroundStyle(faint))
                .font(.host(16))
                .foregroundStyle(navy)
                .focused($focus, equals: field)
                .autocorrectionDisabled()
                .padding(.horizontal, 12)
                .frame(height: 44)
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(active == field ? navy : Color(hex: 0xB9C4D2), lineWidth: active == field ? 1.5 : 1)
                }
        }
    }

    private var homeQuery: Binding<String> {
        Binding { draft.homeQuery } set: { text in
            draft.homeQuery = text
            if let team = draft.home, team.fullName != text { draft.home = nil }
        }
    }

    private var awayQuery: Binding<String> {
        Binding { draft.awayQuery } set: { text in
            draft.awayQuery = text
            if let team = draft.away, team.fullName != text { draft.away = nil }
        }
    }

    private func matches(_ query: String, excluding other: TeamInfo?) -> [TeamInfo] {
        Array(draft.teams.filter { $0 != other && (query.isEmpty || $0.fullName.localizedCaseInsensitiveContains(query)) }.prefix(5))
    }

    private func pick(_ fullName: String, home: Bool) {
        guard let team = draft.teams.first(where: { $0.fullName == fullName }) else { return }
        withAnimation(.snappy) {
            if home {
                draft.home = team
                draft.homeQuery = fullName
            } else {
                draft.away = team
                draft.awayQuery = fullName
            }
            if draft.home != nil && draft.away != nil { teamsOpen = false }
        }
        focus = nil
    }

    // MARK: Fields

    @ViewBuilder private var fields: some View {
        let open = draft.unlocked
        FieldRow(icon: "star", enabled: open) {
            if draft.hasTeams && open {
                filled(draft.title)
            } else {
                TextField("Event name", text: $draft.name, prompt: prompt(draft.namePrompt))
                    .focused($focus, equals: .name)
                    .submitLabel(.next)
                    .onSubmit { focus = .place }
            }
        }
        VStack(spacing: 6) {
            FieldRow(icon: "mappin", enabled: open) {
                if draft.hasTeams && open {
                    filled(draft.home?.stadium ?? "")
                } else {
                    TextField("Location", text: placeQuery, prompt: prompt("Where was it?"))
                        .focused($focus, equals: .place)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .onSubmit { if let first = cities.results.first { choose(first) } }
                }
            }
            if active == .place, draft.city == nil {
                let list = shownField == .place ? AddEventDemo.cities : cities.results
                if !list.isEmpty { Suggestions(items: list, pick: choose).modifier(CardStyle(padding: 0)) }
            }
        }
        Button {
            focus = nil
            withAnimation(.snappy) { pickingDate = true }
        } label: {
            FieldRow(icon: "calendar", enabled: open) {
                if let date = draft.date { Text(longDate(date)) } else { prompt("When was it?") }
            }
        }
        .buttonStyle(RowStyle())
        .disabled(!open)
        PhotosPicker(selection: $picked, maxSelectionCount: max(1, 6 - draft.photos.count), matching: .images) {
            FieldRow(icon: "photo.on.rectangle", enabled: open) {
                if draft.photos.isEmpty {
                    prompt("Upload Pictures")
                } else {
                    Text("\(draft.photos.count) picture\(draft.photos.count > 1 ? "s" : "") uploaded")
                }
                Spacer(minLength: 8)
                if open { Image(systemName: "plus").font(.system(size: 17, weight: .medium)).foregroundStyle(faint) }
            }
        }
        .buttonStyle(RowStyle())
        .disabled(!open || draft.photos.count >= 6)
        if !draft.photos.isEmpty { thumbnails }
    }

    private var placeQuery: Binding<String> {
        Binding { draft.place } set: { text in
            draft.place = text
            if draft.city != text { draft.city = nil }
            cities.search(text)
        }
    }

    private func choose(_ city: String) {
        draft.place = city
        draft.city = city
        focus = nil
    }

    private func prompt(_ text: String) -> Text { Text(text).foregroundStyle(faint) }

    private func filled(_ text: String) -> some View {
        HStack {
            Text(text).lineLimit(1)
            Spacer(minLength: 8)
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color(hex: 0x2F6BB5)).accessibilityHidden(true)
        }
    }

    private var thumbnails: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 70, maximum: 80), spacing: 8)], alignment: .leading, spacing: 8) {
            ForEach(Array(draft.photos.enumerated()), id: \.offset) { index, photo in
                Button { draft.photos.remove(at: index) } label: {
                    Color.clear.frame(height: 70)
                        .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                        .clipShape(.rect(cornerRadius: 10, style: .continuous))
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 19))
                                .symbolRenderingMode(.palette)
                                .foregroundStyle(.white, .black.opacity(0.6))
                                .padding(4)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Remove picture \(index + 1)")
            }
        }
    }

    private func load(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data), draft.photos.count < 6 {
                draft.photos.append(image)
            }
        }
        picked = []
    }

    // MARK: Date and create

    private var calendar: some View {
        ZStack {
            Color.black.opacity(0.5).ignoresSafeArea().onTapGesture { confirmDate() }
            VStack(spacing: 12) {
                DatePicker("Date", selection: Binding { draft.date ?? .now } set: { draft.date = $0 },
                           in: day(1950, 1, 1)...day(2030, 12, 31), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                Button { confirmDate() } label: {
                    Text("Done").font(.host(17, .semibold)).frame(maxWidth: .infinity).frame(height: 30)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding(16)
            .background(.white, in: .rect(cornerRadius: 26, style: .continuous))
            .frame(maxWidth: 360)
            .padding(.horizontal, 24)
            .accessibilityAddTraits(.isModal)
        }
        .transition(.opacity)
    }

    private func confirmDate() {
        if draft.date == nil { draft.date = .now }
        withAnimation(.snappy) { pickingDate = false }
    }

    private func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private var createBar: some View {
        Button {
            onCreate(draft.show)
            dismiss()
        } label: {
            Text("Add Event")
                .font(.host(17, .semibold))
                .foregroundStyle(draft.complete ? .white : Color(hex: 0x5C6878))
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(draft.complete ? Color(hex: 0x0F2850) : Color(hex: 0xD3DAE4), in: .rect(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!draft.complete)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(page.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { edge.frame(height: 0.5) }
    }
}

// MARK: Parts

/// Navy at the top, easing down the whole form and reaching the page color just above the button bar.
struct SheetBackground: View {
    /// The button bar (78) plus the home indicator area (34).
    private let bar: CGFloat = 112

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(stops: [
                .init(color: Color(hex: 0x0A1B3E), location: 0),
                .init(color: Color(hex: 0x133060), location: 0.25),
                .init(color: Color(hex: 0x2C5A96), location: 0.52),
                .init(color: Color(hex: 0x9DB9D9), location: 0.8),
                .init(color: page, location: 1),
            ], startPoint: .top, endPoint: .bottom)
            page.frame(height: bar)
        }
        .accessibilityHidden(true)
    }
}

struct CardStyle: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: .rect(cornerRadius: 18, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(edge, lineWidth: 1) }
    }
}

/// A card's title. Once something is chosen, tapping it folds and unfolds the card.
struct CardHeader<Summary: View>: View {
    let title: String
    let enabled: Bool
    @Binding var open: Bool
    @ViewBuilder let summary: Summary

    var body: some View {
        Button { withAnimation(.snappy) { open.toggle() } } label: {
            HStack {
                Text(title).font(.host(18, .semibold, relativeTo: .headline)).foregroundStyle(navy)
                Spacer(minLength: 8)
                if enabled && !open { summary }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .allowsHitTesting(enabled)
        .accessibilityAddTraits(.isHeader)
    }
}

struct ChoiceCard: View {
    let title: String
    let options: [Choice]
    let selection: Choice?
    @Binding var open: Bool
    let choose: (Choice) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardHeader(title: title, enabled: selection != nil, open: $open) {
                if let selection {
                    Image(systemName: selection.icon)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(navy)
                        .accessibilityLabel(selection.label)
                }
            }
            if open {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    ForEach(options) { option in pill(option) }
                }
            }
        }
        .modifier(CardStyle())
    }

    private func pill(_ option: Choice) -> some View {
        let on = option == selection
        return Button {
            withAnimation(.snappy) {
                choose(option)
                open = false
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: option.icon).font(.system(size: 14, weight: .medium)).frame(minWidth: 17)
                Text(option.label).font(.host(14, .medium, relativeTo: .subheadline)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(on ? .white : navy)
            .frame(maxWidth: .infinity)
            .frame(height: 42)
            .background(on ? navy : .white, in: .capsule)
            .overlay { Capsule().strokeBorder(on ? navy : edge, lineWidth: 1.5) }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

struct FieldRow<Content: View>: View {
    let icon: String
    let enabled: Bool
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(enabled ? navy : faint)
                .frame(width: 24)
                .accessibilityHidden(true)
            content
        }
        .font(.host(16))
        .foregroundStyle(navy)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .frame(minHeight: 52)
        .background(enabled ? .white : Color(hex: 0xE9EEF4), in: .rect(cornerRadius: 14, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(edge, lineWidth: 1) }
        .contentShape(.rect)
        .disabled(!enabled)
    }
}

/// Keeps a locked row as light as the text fields beside it: the plain style would dim it twice.
struct RowStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
}

struct Suggestions: View {
    let items: [String]
    let pick: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(items, id: \.self) { item in
                Button { pick(item) } label: {
                    Text(item)
                        .font(.host(16))
                        .foregroundStyle(navy)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .padding(.horizontal, 14)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                if item != items.last { edge.frame(height: 1) }
            }
        }
    }
}

/// Confetti after an event is added. Still when Reduce Motion is on.
struct Confetti: View {
    /// Holds one moment for a screenshot.
    var held: Double?
    @State private var start = Date.now
    private let colors: [UInt32] = [0x0F2850, 0x1E3A5F, 0x2F6BB5, 0x7FB0E6, 0xC9DDF3, 0xFFD34D]

    var body: some View {
        TimelineView(.animation(paused: held != nil)) { timeline in
            Canvas { context, size in
                let time = held ?? timeline.date.timeIntervalSince(start)
                for index in 0..<150 { draw(index, at: time, in: &context, size: size) }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func noise(_ index: Int, _ salt: Double) -> Double {
        let value = sin(Double(index) * 12.9898 + salt * 78.233) * 43758.5453
        return value - value.rounded(.down)
    }

    private func draw(_ index: Int, at time: Double, in context: inout GraphicsContext, size: CGSize) {
        let spread = (noise(index, 1) - 0.5) * size.width * 1.3
        let burst = 1 - exp(-3 * time)
        let x = size.width / 2 + spread * burst + sin(time * 3 + Double(index)) * 8
        let speed = 190 + noise(index, 2) * 260
        let y = -20 + speed * time + 60 * time * time
        var piece = context
        piece.translateBy(x: x, y: y)
        piece.rotate(by: .radians(time * (2 + noise(index, 3) * 5) + Double(index)))
        piece.opacity = max(0, min(1, 3 - time))
        let height = 11 * abs(cos(time * 4 + Double(index)))
        piece.fill(Path(CGRect(x: -3.5, y: -height / 2, width: 7, height: height + 2)), with: .color(Color(hex: colors[index % colors.count])))
    }
}

// MARK: Screenshots

/// Fills the form to a given step, for the screenshots.
struct AddEventDemo {
    var draft = EventDraft()
    var field: AddEventSheet.Field?
    var pickingDate = false

    static let cities = ["Los Angeles, California, United States", "Los Alamos, New Mexico, United States", "Los Altos, California, United States",
                         "Los Gatos, California, United States", "Los Banos, California, United States"]

    static func step(_ name: String?) -> AddEventDemo {
        var demo = AddEventDemo()
        let sports = eventTypes[0], concert = eventTypes[1], theater = eventTypes[2]
        func team(_ name: String) -> TeamInfo? { mlbTeams.first { $0.name == name } }
        func photo(_ name: String) -> UIImage { UIImage(named: name + ".jpg")! }
        let past = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 20))!
        switch name {
        case "sport":
            demo.draft.type = sports
        case "teams":
            demo.draft.type = sports
            demo.draft.sport = sportTypes[1]
            demo.draft.home = team("Dodgers")
            demo.draft.homeQuery = "Los Angeles Dodgers"
            demo.draft.awayQuery = "San"
            demo.field = .away
        case "ready":
            demo.draft.type = sports
            demo.draft.sport = sportTypes[1]
            demo.draft.home = team("Dodgers")
            demo.draft.away = team("Giants")
            demo.draft.date = Calendar.current.date(from: DateComponents(year: 2026, month: 9, day: 19))
        case "theater":
            demo.draft.type = theater
        case "city":
            demo.draft.type = concert
            demo.draft.name = "Olivia Rodrigo"
            demo.draft.place = "Los"
            demo.field = .place
        case "date", "photos", "done":
            demo.draft.type = concert
            demo.draft.name = "Olivia Rodrigo"
            demo.draft.place = cities[0]
            demo.draft.city = cities[0]
            demo.draft.date = past
            demo.pickingDate = name == "date"
            if name != "date" { demo.draft.photos = [photo("concert"), photo("theater2"), photo("comedy")] }
        default:
            break
        }
        return demo
    }
}
