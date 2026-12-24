import SwiftUI

/// A first version of the event page, built to get the card transition right.
struct EventDetailView: View {
    let event: Event
    let today: EventDay

    @Environment(StatusBar.self) private var statusBar
    @ScaledMetric(relativeTo: .title) private var heroHeight = 400

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                hero
                VStack(alignment: .leading, spacing: 18) {
                    row("calendar", event.day.longText)
                    row("building.columns", event.venueLine)
                    if let location = event.location, location != event.venue {
                        row("mappin.and.ellipse", location)
                    }
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: 700, alignment: .leading)
            }
        }
        .safeAreaPadding(.bottom, FloatingTabBar.clearance)
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .top)
        .onScrollGeometryChange(for: Bool.self) { geometry in
            geometry.contentOffset.y > heroHeight - 40
        } action: { _, isPast in
            statusBar.isPastArtwork = isPast
        }
        .onDisappear { statusBar.isPastArtwork = false }
        .background(Color.paper)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("event-detail")
    }

    private var hero: some View {
        EventArtwork(event: event)
            .overlay {
                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.35), location: 0),
                        .init(color: .clear, location: 0.4),
                        .init(color: event.tint.opacity(0.95), location: 1),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
            }
            .frame(height: heroHeight)
            // Pulling down stretches the photo instead of leaving a gap.
            .visualEffect { content, geometry in
                let pull = max(0, geometry.frame(in: .scrollView).minY)
                return content
                    .scaleEffect(1 + pull / geometry.size.height, anchor: .bottom)
            }
            .overlay(alignment: .bottomLeading) { heroText.padding(20) }
    }

    private var heroText: some View {
        VStack(alignment: .leading, spacing: 12) {
            if event.isUpcoming(on: today) {
                CountdownPill(text: event.day.countdown(from: today))
            }
            Text(event.displayTitle)
                .font(event.titleFont(size: 38))
                .textCase(event.titleCase)
                .lineLimit(3)
                .minimumScaleFactor(0.6)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.35), radius: 4, y: 1)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private func row(_ symbol: String, _ text: String) -> some View {
        Label {
            Text(text)
                .font(.outfit(17))
                .foregroundStyle(Color.navy)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(Color.secondaryInk)
                .frame(width: 28)
        }
    }
}
