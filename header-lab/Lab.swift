import SwiftUI

// Throwaway comparison app for the Home header. Every bar, button and menu is a system component.

let paper = Color(red: 0.957, green: 0.949, blue: 0.929)
let navy = Color(red: 0.118, green: 0.227, blue: 0.373)
let args = ProcessInfo.processInfo.arguments
func arg(_ name: String) -> String? {
    guard let i = args.firstIndex(of: "-" + name), i + 1 < args.count else { return nil }
    return args[i + 1]
}

@main struct LabApp: App {
    var body: some Scene {
        WindowGroup {
            LogoHeader(shareOnly: arg("variant") == "shareonly")
        }
    }
}

struct Wordmark: View {
    var size: CGFloat = 34
    var body: some View {
        Text("Front Row")
            .font(.custom("InstrumentSerif-Italic", size: size, relativeTo: .largeTitle))
            .fixedSize()
            .accessibilityAddTraits(.isHeader)
    }
}

struct FilterMenu: View {
    @State private var type = "All types"
    @State private var year = "All years"
    var body: some View {
        Menu("Filter", systemImage: "line.3.horizontal.decrease") {
            Picker("Type", selection: $type) {
                ForEach(["All types", "Sports", "Concerts", "Theater", "Comedy"], id: \.self) { Text($0) }
            }.pickerStyle(.menu)
            Picker("Year", selection: $year) {
                ForEach(["All years", "2026", "2025", "2024"], id: \.self) { Text($0) }
            }.pickerStyle(.menu)
        }
    }
}

/// Search and filter share one glass capsule. Share gets its own at the far right.
struct Actions: ToolbarContent {
    var shareOnly = false
    var body: some ToolbarContent {
        if !shareOnly {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Search", systemImage: "magnifyingglass") {}
                FilterMenu()
            }
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
        }
        ToolbarItem(placement: .topBarTrailing) {
            ShareLink(item: "My events on Front Row")
        }
    }
}

/// Neutral stand-ins, so only the header is being judged.
struct Blank: View {
    var body: some View {
        VStack(spacing: 14) {
            ForEach(0..<9, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 20).fill(.black.opacity(0.07)).frame(height: 160)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 60)
        .accessibilityHidden(true)
    }
}

/// Scrolls by itself when asked, for screenshots and recordings.
struct AutoScroll: ViewModifier {
    @State private var position = ScrollPosition(edge: .top)
    let distance: CGFloat
    func body(content: Content) -> some View {
        content.scrollPosition($position).task {
            let state = arg("state")
            guard state == "scrolled" || state == "motion" else { return }
            try? await Task.sleep(for: .seconds(state == "motion" ? 2.5 : 1))
            withAnimation(.easeInOut(duration: 1.8)) { position.scrollTo(y: distance) }
            guard state == "motion" else { return }
            try? await Task.sleep(for: .seconds(3))
            withAnimation(.easeInOut(duration: 1.8)) { position.scrollTo(edge: .top) }
        }
    }
}

// The logo sits in the system bar, level with the buttons.
struct LogoHeader: View {
    var shareOnly = false
    var body: some View {
        NavigationStack {
            ScrollView { Blank() }
                .modifier(AutoScroll(distance: 230))
                .background(paper)
                .navigationTitle("Front Row")
                .toolbarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Wordmark().foregroundStyle(navy) }
                        .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .title) { Color.clear.frame(width: 1, height: 1) }
                    Actions(shareOnly: shareOnly)
                }
        }
        .tint(navy)
    }
}
