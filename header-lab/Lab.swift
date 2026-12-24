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
            switch arg("variant") {
            case "B": TitleHeader()
            case "C": PictureHeader()
            default: LogoHeader()
            }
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

struct Actions: ToolbarContent {
    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button("Search", systemImage: "magnifyingglass") {}
            FilterMenu()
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

// A. The logo sits in the system bar, level with the buttons.
struct LogoHeader: View {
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
                    Actions()
                }
        }
        .tint(navy)
    }
}

// B. Apple's large title, which is also the menu for what the list shows.
struct TitleHeader: View {
    @State private var scope = "All events"
    var scopes: some View {
        Picker("Show", selection: $scope) {
            ForEach(["All events", "Upcoming", "Past"], id: \.self) { Text($0) }
        }
    }
    var body: some View {
        NavigationStack {
            ScrollView { Blank() }
                .modifier(AutoScroll(distance: 230))
                .background(paper)
                .navigationTitle(scope)
                .navigationSubtitle("Lakers vs Celtics in 4 days")
                .toolbarTitleDisplayMode(.large)
                .toolbarTitleMenu { scopes }
                .toolbar {
                    ToolbarItem(placement: .largeTitle) {
                        Menu { scopes } label: {
                            HStack(spacing: 8) {
                                Text(scope).font(.largeTitle.bold())
                                Image(systemName: "chevron.down").font(.headline).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .tint(.primary)
                    }
                    Actions()
                }
        }
        .tint(navy)
    }
}

// C. The next event's picture runs behind a clear system bar and stretches when pulled.
struct PictureHeader: View {
    @State private var overPicture = true
    let height: CGFloat = 430
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    hero
                    Blank().environment(\.colorScheme, .light)
                }
            }
            .modifier(AutoScroll(distance: 470))
            .ignoresSafeArea(edges: .top)
            .scrollEdgeEffectHidden(overPicture, for: .top)
            .background(paper)
            .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y < height - 110 } action: { _, now in
                withAnimation(.smooth(duration: 0.25)) { overPicture = now }
            }
            .navigationTitle("Front Row")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Wordmark().foregroundStyle(overPicture ? .white : navy)
                }
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .title) { Color.clear.frame(width: 1, height: 1) }
                Actions()
            }
        }
        .tint(overPicture ? .white : navy)
        .preferredColorScheme(overPicture ? .dark : .light)
    }

    var hero: some View {
        Color.clear
            .frame(height: height)
            .overlay {
                Image(uiImage: UIImage(named: "basketball.jpg")!)
                    .resizable().scaledToFill()
                    .accessibilityHidden(true)
            }
            .overlay {
                LinearGradient(stops: [.init(color: .black.opacity(0.45), location: 0),
                                       .init(color: .clear, location: 0.35),
                                       .init(color: .black.opacity(0.1), location: 0.5),
                                       .init(color: .black.opacity(0.8), location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
            .clipped()
            .visualEffect { content, proxy in
                let pull = max(0, proxy.frame(in: .scrollView).minY)
                return content.scaleEffect(1 + pull / proxy.size.height, anchor: .bottom)
            }
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("In 4 days").font(.headline)
                    Text("Lakers vs Celtics").font(.largeTitle.bold())
                    Text("December 28, 2026 at Crypto.com Arena").font(.subheadline).opacity(0.85)
                }
                .foregroundStyle(.white)
                .padding(20)
            }
    }
}
