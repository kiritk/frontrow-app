import SwiftUI

struct RootView: View {
    private enum Screen: Hashable {
        case events, map, stats, add
    }

    private enum Sheet: String, Identifiable {
        case add = "Add an event"
        case profile = "Profile"
        var id: String { rawValue }
    }

    @State private var screen = Screen.events
    @State private var sheet: Sheet?

    var body: some View {
        TabView(selection: selection) {
            Tab("Events", systemImage: "ticket", value: .events) {
                HomeView(onAdd: { sheet = .add }, onProfile: { sheet = .profile })
            }
            Tab("Map", systemImage: "map", value: .map) {
                NotBuiltYet(title: "Map", systemImage: "map")
            }
            Tab("Stats", systemImage: "chart.bar", value: .stats) {
                ContentUnavailableView("Coming Soon...", systemImage: "chart.bar")
                    .background(Color.paper)
            }
            // The search role is what places a tab in its own circle beside the
            // bar. Selecting it opens the form instead.
            Tab("Add event", systemImage: "plus", value: .add, role: .search) {
                Color.paper
            }
        }
        .tint(.navy)
        .sheet(item: $sheet) { sheet in
            NotBuiltYet(title: sheet.rawValue, systemImage: "hammer")
                .presentationDetents([.medium])
        }
    }

    private var selection: Binding<Screen> {
        Binding(
            get: { screen },
            set: { newValue in
                if newValue == .add { sheet = .add } else { screen = newValue }
            }
        )
    }
}

/// Marks a part of the app that the rebuild hasn't reached.
private struct NotBuiltYet: View {
    let title: String
    let systemImage: String

    var body: some View {
        ContentUnavailableView(
            title, systemImage: systemImage,
            description: Text("This part of the new app isn't built yet.")
        )
        .background(Color.paper)
    }
}
