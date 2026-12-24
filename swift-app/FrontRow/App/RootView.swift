import SwiftUI

struct RootView: View {
    @State private var tab = AppTab.events
    @State private var homePath: [HomeRoute] = []
    @State private var isAdding = false
    @Environment(StatusBar.self) private var statusBar

    var body: some View {
        // Every screen stays alive, so each keeps its place when you return.
        ZStack {
            screen(.events) { HomeView(path: $homePath, onAdd: { isAdding = true }) }
            screen(.map) { NotBuiltYet(title: "Map", systemImage: "map") }
            screen(.stats) { NotBuiltYet(title: "Stats", systemImage: "chart.bar") }
            screen(.profile) { ProfileView() }
        }
        .overlay(alignment: .bottom) { fade }
        .overlay(alignment: .bottom) {
            FloatingTabBar(selection: tab, onSelect: select, onAdd: { isAdding = true })
        }
        .onChange(of: tab) { statusBar.isOnEventsTab = tab == .events }
        .ignoresSafeArea(.keyboard)
        .tint(.navy)
        .sensoryFeedback(.selection, trigger: tab)
        .sensoryFeedback(.impact(weight: .medium), trigger: isAdding) { _, isAdding in isAdding }
        .sheet(isPresented: $isAdding) {
            NotBuiltYet(title: "Add an event", systemImage: "hammer")
                .presentationDetents([.medium])
        }
    }

    private func screen(_ screen: AppTab, @ViewBuilder content: () -> some View) -> some View {
        content()
            .opacity(tab == screen ? 1 : 0)
            .allowsHitTesting(tab == screen)
            .accessibilityHidden(tab != screen)
    }

    /// Clear glass doesn't adapt to what is behind it, so the page fades out
    /// under the bar to keep the icons readable.
    private var fade: some View {
        Color.clear
            .frame(height: 96)
            .background(
                LinearGradient(colors: [Color.paper.opacity(0), Color.paper.opacity(0.8)],
                               startPoint: .top, endPoint: .bottom),
                ignoresSafeAreaEdges: .bottom
            )
            .allowsHitTesting(false)
    }

    private func select(_ newTab: AppTab) {
        // Tapping the open tab goes back to its first page.
        if newTab == tab, newTab == .events { homePath.removeAll() }
        tab = newTab
    }
}

/// Marks a part of the app that the rebuild hasn't reached.
struct NotBuiltYet: View {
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
