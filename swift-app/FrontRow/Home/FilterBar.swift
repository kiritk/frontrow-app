import SwiftUI

/// One row of three menus: All events, Type and Year.
struct FilterBar: View {
    @Binding var filter: HomeFilter
    let events: [Event]
    let today: EventDay

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                chip(
                    label: filter.upcomingOnly ? "Upcoming" : "All events",
                    isActive: filter.upcomingOnly, id: "filter-when",
                    options: [
                        Option(value: false, title: "All events", count: events.count),
                        Option(value: true, title: "Upcoming",
                               count: events.count { $0.isUpcoming(on: today) }),
                    ],
                    selection: $filter.upcomingOnly
                )
                chip(
                    label: filter.type?.label ?? "Type",
                    isActive: filter.type != nil, id: "filter-type",
                    options: [Option(value: nil, title: "All types", count: events.count)]
                        + typeOptions,
                    selection: $filter.type
                )
                chip(
                    label: filter.year.map { String($0) } ?? "Year",
                    isActive: filter.year != nil, id: "filter-year",
                    options: [Option(value: nil, title: "All years", count: events.count)]
                        + yearOptions,
                    selection: $filter.year
                )
                if filter.isActive {
                    Button("Clear") { filter = .none }
                        .font(.outfit(14, .medium, relativeTo: .subheadline))
                        .foregroundStyle(Color.navy)
                        .padding(.horizontal, 6)
                        .frame(minHeight: 44)
                        .transition(.opacity)
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .animation(.frontRow, value: filter)
        .sensoryFeedback(.selection, trigger: filter)
    }

    private struct Option<Value: Hashable>: Identifiable {
        let value: Value
        let title: String
        let count: Int
        var id: Value { value }
    }

    private var typeOptions: [Option<EventType?>] {
        EventType.allCases.compactMap { type in
            let count = events.count { $0.type == type }
            return count == 0 ? nil : Option(value: type, title: type.label, count: count)
        }
    }

    private var yearOptions: [Option<Int?>] {
        Dictionary(grouping: events, by: \.day.year)
            .sorted { $0.key > $1.key }
            .map { Option(value: $0.key, title: String($0.key), count: $0.value.count) }
    }

    private func chip<Value: Hashable>(
        label: String, isActive: Bool, id: String,
        options: [Option<Value>], selection: Binding<Value>
    ) -> some View {
        Menu {
            ForEach(options) { option in
                Toggle(isOn: Binding(
                    get: { selection.wrappedValue == option.value },
                    set: { _ in selection.wrappedValue = option.value }
                )) {
                    Text(option.title)
                    Text(HomeFeed.countText(option.count))
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text(label)
                    .font(.outfit(14, .medium, relativeTo: .subheadline))
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(isActive ? .white : Color.navy)
            .padding(.horizontal, 14)
            .frame(minHeight: 36)
            .background(isActive ? Color.navy : .white, in: .capsule)
            .overlay { Capsule().strokeBorder(isActive ? .clear : Color.chipBorder) }
            .padding(.vertical, 4)
            .contentShape(.rect)
        }
        .accessibilityIdentifier(id)
    }
}
