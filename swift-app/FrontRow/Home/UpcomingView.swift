import SwiftUI

/// Every upcoming event, soonest first.
struct UpcomingView: View {
    let today: EventDay
    let cards: Namespace.ID

    @Environment(EventStore.self) private var store

    var body: some View {
        let events = HomeFeed.upcoming(in: store.events, today: today)

        VStack(spacing: 0) {
            Text(events.count == 1 ? "1 Upcoming Event" : "\(events.count) Upcoming Events")
                .font(.outfit(28, .semibold, relativeTo: .title))
                .foregroundStyle(.white)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
            ScrollView {
                LazyVGrid(columns: TicketGrid.columns, spacing: 12) {
                    ForEach(events) { event in
                        EventLink(event: event, today: today, cards: cards)
                    }
                }
                .padding(16)
            }
            .safeAreaPadding(.bottom, FloatingTabBar.clearance)
            .scrollIndicators(.hidden)
            .background(Color.paper)
            .clipShape(SheetShape())
        }
        .background(alignment: .top) {
            Rectangle().fill(.headerBlue).frame(height: 260).ignoresSafeArea()
        }
        .background(Color.paper)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }
}
