import SwiftUI

// Throwaway comparison app for the Home header. Every bar, button and menu is a system component.

let navy = Color(red: 0.118, green: 0.227, blue: 0.373)
let args = ProcessInfo.processInfo.arguments
func arg(_ name: String) -> String? {
    guard let i = args.firstIndex(of: "-" + name), i + 1 < args.count else { return nil }
    return args[i + 1]
}

@main struct LabApp: App {
    var body: some Scene {
        WindowGroup { HomeShell() }
    }
}

/// The ticket and the name, in Belgrano.
struct Logo: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(uiImage: UIImage(named: "ticket.png")!)
                .resizable().scaledToFit().frame(width: 32)
                .accessibilityHidden(true)
            Text("Front Row")
                .font(.custom("Belgrano-Regular", size: 26, relativeTo: .title))
                .foregroundStyle(.white)
        }
        .fixedSize()
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Blue light from the lower left, with a fine film grain.
struct HeaderBackground: View {
    var body: some View {
        MeshGradient(width: 3, height: 3, points: [
            [0, 0], [0.5, 0], [1, 0],
            [0, 0.5], [0.45, 0.5], [1, 0.5],
            [0, 1], [0.5, 1], [1, 1],
        ], colors: [
            rgb(40, 78, 148), rgb(17, 47, 119), rgb(18, 50, 125),
            rgb(58, 101, 173), rgb(29, 66, 138), rgb(19, 55, 133),
            rgb(82, 130, 203), rgb(41, 88, 160), rgb(20, 62, 142),
        ])
        .overlay {
            Image(uiImage: UIImage(cgImage: UIImage(named: "grain.png")!.cgImage!, scale: 3, orientation: .up))
                .resizable(resizingMode: .tile)
        }
        .accessibilityHidden(true)
    }

    private func rgb(_ r: Double, _ g: Double, _ b: Double) -> Color {
        Color(red: r / 255, green: g / 255, blue: b / 255)
    }
}

/// Neutral stand-ins, so only the header is being judged.
struct Blank: View {
    var body: some View {
        VStack(spacing: 14) {
            ForEach(0..<9, id: \.self) { index in
                RoundedRectangle(cornerRadius: 20).fill(.black.opacity(0.07)).frame(height: 160)
                    .overlay {
                        // Pictures only to check how the glass bar reads over them.
                        if arg("variant") == "pictures" {
                            Image(uiImage: UIImage(named: index % 2 == 0 ? "baseball.jpg" : "concert.jpg")!)
                                .resizable().scaledToFill()
                        }
                    }
                    .clipShape(.rect(cornerRadius: 20))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 20)
        .padding(.bottom, 110)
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

/// Home: the system navigation bar over the blue, and a white sheet that holds the events.
struct HomeShell: View {
    var body: some View {
        NavigationStack {
            ScrollView { Blank() }
                .modifier(AutoScroll(distance: 230))
                .background(.white)
                .clipShape(.rect(topLeadingRadius: 32, topTrailingRadius: 32, style: .continuous))
                .padding(.top, 18)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .bottom) { BottomBar() }
                .environment(\.colorScheme, .light)
                .background(alignment: .top) {
                    HeaderBackground().frame(height: 200).ignoresSafeArea(edges: .top)
                }
                .navigationTitle("Front Row")
                .toolbarTitleDisplayMode(.inline)
                .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { Logo() }
                        .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .title) { Color.clear.frame(width: 1, height: 1) }
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: "My events on Front Row") {
                            Image(systemName: "square.and.arrow.up").foregroundStyle(.white)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(Color(red: 0.23, green: 0.36, blue: 0.64))
                        .accessibilityLabel("Share")
                    }
                }
        }
        // White clock and battery over the blue.
        .preferredColorScheme(.dark)
    }
}

/// Four icons on clear glass, with the add button on its own at the right.
struct BottomBar: View {
    @State private var selection = 0
    private let tabs = [("Events", "ticket.fill"), ("Map", "map.fill"),
                        ("Stats", "chart.bar.fill"), ("Profile", "person.fill")]

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 0) {
                ForEach(tabs.indices, id: \.self) { index in
                    Button { selection = index } label: {
                        Image(systemName: tabs[index].1)
                            .font(.system(size: 21, weight: .medium))
                            .foregroundStyle(Color(red: 0.059, green: 0.137, blue: 0.251).opacity(selection == index ? 1 : 0.8))
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .background { if selection == index { Capsule().fill(navy.opacity(0.12)) } }
                            .contentShape(.capsule)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tabs[index].0)
                    .accessibilityAddTraits(selection == index ? .isSelected : [])
                }
            }
            .padding(4)
            // Clear glass doesn't adapt to dark pictures, so a thin white layer keeps the icons readable.
            .background(.white.opacity(0.5), in: .capsule)
            .glassEffect(.clear, in: .capsule)
            // Clear glass has no edge of its own over white.
            .overlay { Capsule().strokeBorder(navy.opacity(0.1), lineWidth: 0.5) }
            .shadow(color: navy.opacity(0.14), radius: 16, y: 6)
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isTabBar)

            Button {} label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 62, height: 62)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .glassEffect(.regular.tint(navy).interactive(), in: .circle)
            .accessibilityLabel("Add event")
        }
        .frame(maxWidth: 420)
        .padding(.horizontal, 20)
        .padding(.bottom, 4)
    }
}
