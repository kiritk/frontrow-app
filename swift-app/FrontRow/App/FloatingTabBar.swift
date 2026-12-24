import SwiftUI

enum AppTab: CaseIterable, Identifiable {
    case events, map, stats, profile

    var id: Self { self }

    /// Read by VoiceOver. The bar itself shows only icons.
    var title: String {
        switch self {
        case .events: "Events"
        case .map: "Map"
        case .stats: "Stats"
        case .profile: "Profile"
        }
    }

    var symbol: String {
        switch self {
        case .events: "ticket.fill"
        case .map: "map.fill"
        case .stats: "chart.bar.fill"
        case .profile: "person.fill"
        }
    }
}

/// Icons on a capsule of clear glass, with a navy add button in the middle.
///
/// The system tab bar only comes in regular glass, so this draws its own bar
/// from the same Apple material.
struct FloatingTabBar: View {
    /// Space a scrolling screen leaves so its last row clears the bar.
    static let clearance: CGFloat = 80

    let selection: AppTab
    let onSelect: (AppTab) -> Void
    let onAdd: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var highlight

    var body: some View {
        HStack(spacing: 0) {
            tab(.events)
            tab(.map)
            addButton
            tab(.stats)
            tab(.profile)
        }
        .padding(4)
        .glassEffect(.clear, in: .capsule)
        .frame(maxWidth: 400)
        .padding(.horizontal, 21)
        .padding(.bottom, 4)
        .animation(reduceMotion ? nil : .frontRow, value: selection)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
        .accessibilityIdentifier("tab-bar")
    }

    private func tab(_ tab: AppTab) -> some View {
        let isSelected = tab == selection
        return Button { onSelect(tab) } label: {
            Image(systemName: tab.symbol)
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(Color.navy.opacity(isSelected ? 1 : 0.6))
                .frame(maxWidth: .infinity, minHeight: 56)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(Color.navy.opacity(0.12))
                            .matchedGeometryEffect(id: "highlight", in: highlight)
                    }
                }
                .contentShape(.capsule)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityShowsLargeContentViewer { Label(tab.title, systemImage: tab.symbol) }
    }

    private var addButton: some View {
        Button(action: onAdd) {
            Image(systemName: "plus")
                .font(.system(size: 21, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(Color.navy, in: .circle)
                .frame(maxWidth: .infinity, minHeight: 56)
                .contentShape(.capsule)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("Add event")
        .accessibilityShowsLargeContentViewer { Label("Add event", systemImage: "plus") }
    }
}
