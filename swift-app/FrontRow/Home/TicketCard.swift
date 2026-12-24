import SwiftUI

struct TicketCard: View {
    let event: Event
    let today: EventDay

    /// 160 points at the default text size, taller when text is larger.
    @ScaledMetric(relativeTo: .title2) private var height = 160

    var body: some View {
        ZStack(alignment: .leading) {
            EventArtwork(event: event)
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.45), location: 0),
                    .init(color: .black.opacity(0.05), location: 0.45),
                    .init(color: event.tint.opacity(0.9), location: 1),
                ],
                startPoint: .top, endPoint: .bottom
            )
            details
                .padding(.top, 16)
                .padding(.bottom, 14)
                .padding(.leading, 18)
                .padding(.trailing, TicketShape.stubWidth + 12)
            TearLine()
                .stroke(.white.opacity(0.75), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
        }
        .frame(height: height)
        .clipShape(TicketShape())
        .contentShape(TicketShape())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityIdentifier("ticket-\(event.id)")
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                Text(event.day.longText)
                    .font(.outfit(16, .medium))
                if event.isUpcoming(on: today) {
                    CountdownPill(text: event.day.countdown(from: today))
                }
            }
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.venueLine)
                        .font(.outfit(13, relativeTo: .footnote))
                        .opacity(0.9)
                    Text(event.displayTitle)
                        .font(event.titleFont(size: 25))
                        .textCase(event.titleCase)
                        .minimumScaleFactor(0.7)
                }
                .lineLimit(1)
                Spacer(minLength: 0)
            }
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.35), radius: 3, y: 1)
    }

    private var accessibilityText: String {
        var parts = [event.displayTitle, event.venueLine, event.day.longText]
        if event.isUpcoming(on: today) { parts.append(event.day.countdown(from: today)) }
        return parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

struct CountdownPill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.outfit(12, .semibold, relativeTo: .caption))
            .foregroundStyle(Color.navy)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(.white, in: .capsule)
            .fixedSize()
            .compositingGroup()
    }
}

/// Stands in for the Upcoming section when nothing is coming up. About half the
/// height of a ticket, so it doesn't crowd past events.
struct UpcomingPlaceholder: View {
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "ticket")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Color.navy)
                .frame(width: 40, height: 40)
                .background(Color(hex: 0xE9EDF3), in: .rect(cornerRadius: 12))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text("No upcoming events")
                    .font(.outfit(15, .semibold, relativeTo: .subheadline))
                    .foregroundStyle(Color.navy)
                Text("Got tickets? Add your event here.")
                    .font(.outfit(13, relativeTo: .footnote))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer(minLength: 0)
            Button("Add", action: onAdd)
                .font(.outfit(14, .semibold, relativeTo: .subheadline))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .frame(minHeight: 36)
                .background(Color.navy, in: .capsule)
                .buttonStyle(PressableStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(minHeight: 76)
        .background(Color(hex: 0xFBFAF7), in: .rect(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .strokeBorder(Color(hex: 0xC9C2B3), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        }
    }
}
