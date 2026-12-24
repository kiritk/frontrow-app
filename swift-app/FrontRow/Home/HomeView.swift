import SwiftUI

enum HomeRoute: Hashable {
    case event(Event.ID)
    case upcoming
}

struct HomeView: View {
    let onAdd: () -> Void
    let onProfile: () -> Void

    @Environment(EventStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var path: [HomeRoute] = []
    @State private var filter = HomeFilter.none
    @State private var today = EventDay(.now)
    @Namespace private var cards

    var body: some View {
        let feed = HomeFeed(events: store.events, filter: filter, today: today)

        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                header
                VStack(spacing: 0) {
                    FilterBar(filter: $filter, events: store.events, today: today)
                        .padding(.top, 14)
                    list(feed)
                }
                .background(Color.paper)
                .clipShape(.rect(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous))
                .ignoresSafeArea(edges: .bottom)
            }
            .background(alignment: .top) {
                Rectangle().fill(.headerBlue).frame(height: 220).ignoresSafeArea()
            }
            .background(Color.paper)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: HomeRoute.self) { route in
                switch route {
                case .upcoming:
                    UpcomingView(today: today, cards: cards)
                case .event(let id):
                    if let event = store.event(id: id) {
                        EventDetailView(event: event, today: today)
                            .navigationTransition(.zoom(sourceID: id, in: cards))
                    }
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: path) { old, new in new.count > old.count }
        .onChange(of: scenePhase) {
            // The app may have been left open overnight.
            if scenePhase == .active { today = EventDay(.now) }
        }
    }

    private var header: some View {
        HStack {
            Text("Front Row")
                .font(.wordmark(27))
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: onProfile) {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 28, weight: .light))
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Profile")
        }
        .foregroundStyle(.white)
        .padding(.leading, 20)
        .padding(.trailing, 12)
        .padding(.top, 4)
        .padding(.bottom, 10)
    }

    private func list(_ feed: HomeFeed) -> some View {
        ScrollView {
            LazyVGrid(columns: TicketGrid.columns, spacing: 12) {
                if feed.showsUpcomingPlaceholder {
                    Section {
                    } header: {
                        SectionHeader(title: "Upcoming")
                        UpcomingPlaceholder(onAdd: onAdd)
                    }
                }
                switch feed.content {
                case .noMatches:
                    Section {
                    } header: {
                        noMatches
                    }
                case .sections(let sections):
                    ForEach(sections) { section in
                        Section {
                            ForEach(section.events) { event in
                                EventLink(event: event, today: today, cards: cards)
                            }
                        } header: {
                            SectionHeader(
                                title: section.title, detail: section.detail,
                                onViewAll: section.showsViewAll ? { path.append(.upcoming) } : nil
                            )
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .animation(.frontRow, value: filter)
        .accessibilityIdentifier("home-list")
    }

    private var noMatches: some View {
        VStack(spacing: 10) {
            Text("No events match these filters")
                .font(.outfit(16, .medium))
            Button("Clear filters") { filter = .none }
                .font(.outfit(14, .semibold, relativeTo: .subheadline))
                .frame(minHeight: 44)
        }
        .foregroundStyle(Color.navy)
        .padding(.top, 48)
    }
}

enum TicketGrid {
    /// One column on iPhone, two or more on iPad.
    static let columns = [GridItem(.adaptive(minimum: 320, maximum: 560), spacing: 16)]
}

/// A ticket that grows into its detail page when tapped.
struct EventLink: View {
    let event: Event
    let today: EventDay
    let cards: Namespace.ID

    var body: some View {
        NavigationLink(value: HomeRoute.event(event.id)) {
            TicketCard(event: event, today: today)
        }
        .buttonStyle(PressableStyle())
        .matchedTransitionSource(id: event.id, in: cards) { source in
            source.clipShape(.rect(cornerRadius: 18))
        }
        .shadow(color: Color.navy.opacity(0.16), radius: 8, y: 5)
    }
}

struct SectionHeader: View {
    let title: String
    var detail: String?
    var onViewAll: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.outfit(17, .semibold, relativeTo: .headline))
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let onViewAll {
                Button("View all", action: onViewAll)
                    .font(.outfit(14, .medium, relativeTo: .subheadline))
            } else if let detail {
                Text(detail)
                    .font(.outfit(13, relativeTo: .footnote))
                    .foregroundStyle(Color.secondaryInk)
            }
        }
        .foregroundStyle(Color.navy)
        .padding(.horizontal, 4)
        .padding(.top, 14)
    }
}
