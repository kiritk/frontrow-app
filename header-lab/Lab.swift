import SwiftUI
import UIKit

// Throwaway comparison app for the Home header. Every bar, button and menu is a system component.

let navy = Color(red: 0.118, green: 0.227, blue: 0.373)
let args = ProcessInfo.processInfo.arguments
func arg(_ name: String) -> String? {
    guard let i = args.firstIndex(of: "-" + name), i + 1 < args.count else { return nil }
    return args[i + 1]
}

/// Starts through UIKit so the clock can be white over the header while menus and sheets stay light.
@main final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = HomeController(rootView: AnyView(HomeShell().task { await openFilter() }))
        window.makeKeyAndVisible()
        self.window = window
    }
}

final class HomeController: UIHostingController<AnyView> {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    override var childForStatusBarStyle: UIViewController? { nil }
}

/// For the screenshot of the open filter: presses the real menu button.
@MainActor func openFilter() async {
    guard arg("state") == "menu" else { return }
    try? await Task.sleep(for: .seconds(2))
    var found: [String] = []
    func search(_ view: UIView) -> UIButton? {
        if let control = view as? UIControl { found.append("\(type(of: control)) menu=\(control.isContextMenuInteractionEnabled) \(control.convert(control.bounds, to: nil))") }
        if let button = view as? UIButton, button.isContextMenuInteractionEnabled || button.menu != nil { return button }
        for child in view.subviews { if let hit = search(child) { return hit } }
        return nil
    }
    let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
    let button = windows.lazy.compactMap { search($0) }.first
    button?.performPrimaryAction()
    let note = "pressed: \(button != nil)\n" + found.joined(separator: "\n")
    try? note.write(to: .documentsDirectory.appending(path: "menu.txt"), atomically: true, encoding: .utf8)
}

/// The ticket and the name, in Belgrano.
struct Logo: View {
    var body: some View {
        HStack(spacing: 8) {
            // The ticket goes here once its artwork is cleared for the app.
            Color.clear.frame(width: 32, height: 28)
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
            rgb(20, 42, 82), rgb(9, 24, 56), rgb(8, 23, 54),
            rgb(29, 56, 101), rgb(14, 34, 73), rgb(10, 27, 62),
            rgb(42, 74, 124), rgb(21, 47, 91), rgb(12, 32, 72),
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

/// Home: the system navigation bar over the blue, and a white sheet that holds the attended events.
/// When the next event is less than 14 days away, its picture takes over the top 35% of the screen.
struct HomeShell: View {
    @State private var added: [Show] = arg("state") == "done" ? [AddEventDemo.step("done").draft.show] : []
    @State private var adding = arg("variant") == "add" && arg("state") != "done"
    @State private var celebrating = arg("state") == "done"
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var upcoming: [Show] {
        let samples = arg("variant") != "takeover" ? otherUpcoming : [nextShow] + otherUpcoming
        return (samples + added.filter { $0.daysLeft != nil }).sorted { ($0.daysLeft ?? 0) < ($1.daysLeft ?? 0) }
    }
    /// 0 with the picture fully open, 1 once the sheet has slid up to the navigation bar.
    @State private var closed: CGFloat = 0

    /// The soonest event, when it is close enough to take over the top.
    private var next: Show? { upcoming.first { ($0.daysLeft ?? .max) < 14 } }

    var body: some View {
        NavigationStack {
            GeometryReader { page in
                let screen = page.size.height + page.safeAreaInsets.top + page.safeAreaInsets.bottom
                let sheetTop = page.safeAreaInsets.top + 11
                let open: CGFloat = next != nil ? max(140, screen * 0.35 - sheetTop) : 0

                ScrollView {
                    VStack(spacing: 0) {
                        if let next {
                            NextEvent(show: next)
                                .frame(height: open, alignment: .bottom)
                                .opacity(1 - closed * 1.6)
                        }
                        HomeContent(upcoming: upcoming, added: added.filter { $0.daysLeft == nil })
                            .frame(maxWidth: .infinity, minHeight: screen, alignment: .top)
                            .background {
                                // Runs on past the end, so pulling up never shows the picture.
                                UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32, style: .continuous)
                                    .fill(.white)
                                    .padding(.bottom, -1000)
                            }
                    }
                }
                .scrollIndicators(.hidden)
                .modifier(AutoScroll(distance: 380))
                .onScrollGeometryChange(for: CGFloat.self) { scroll in
                    open > 0 ? min(1, max(0, (scroll.contentOffset.y + scroll.contentInsets.top) / open)) : 0
                } action: { _, value in
                    closed = value
                }
                .clipShape(.rect(topLeadingRadius: 32, topTrailingRadius: 32, style: .continuous))
                .padding(.top, 11)
                .ignoresSafeArea(edges: .bottom)
                .overlay(alignment: .bottom) { BottomBar { adding = true } }
                .environment(\.colorScheme, .light)
                .background(alignment: .top) {
                    ZStack(alignment: .top) {
                        HeaderBackground().frame(height: 200)
                        if let next {
                            TakeoverPicture(show: next)
                                .frame(height: sheetTop + open + 34)
                                .opacity(1 - closed)
                        }
                    }
                    .ignoresSafeArea(edges: .top)
                }
            }
            .navigationTitle("Front Row")
            .toolbarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Logo() }
                    .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .title) { Color.clear.frame(width: 1, height: 1) }
                ToolbarItem(placement: .topBarTrailing) {
                    // The bar puts its own Liquid Glass behind the button.
                    ShareLink(item: "My events on Front Row") {
                        Image(systemName: "square.and.arrow.up").foregroundStyle(.white)
                    }
                    .accessibilityLabel("Share")
                }
            }
        }
        .overlay { if celebrating && !reduceMotion { Confetti(held: arg("state") == "done" ? 1.3 : nil) } }
        .sheet(isPresented: $adding) {
            AddEventSheet(demo: .step(arg("variant") == "add" ? arg("state") : nil)) { show in
                withAnimation(.snappy) { added.insert(show, at: 0) }
                celebrate()
            }
        }
        .sensoryFeedback(.success, trigger: added.count)
        .sensoryFeedback(.impact(weight: .heavy), trigger: adding) { _, now in now }
    }

    private func celebrate() {
        celebrating = true
        Task {
            try? await Task.sleep(for: .seconds(3))
            celebrating = false
        }
    }
}

/// The next event's picture, darkened behind the logo and behind the words.
struct TakeoverPicture: View {
    let show: Show

    var body: some View {
        Color.black
            .overlay {
                Image(uiImage: UIImage(named: show.art + ".jpg")!).resizable().scaledToFill()
            }
            .overlay {
                LinearGradient(stops: [
                    .init(color: .black.opacity(0.55), location: 0),
                    .init(color: .black.opacity(0.1), location: 0.42),
                    .init(color: .black.opacity(0.2), location: 0.55),
                    .init(color: .black.opacity(0.8), location: 0.9),
                ], startPoint: .top, endPoint: .bottom)
            }
            .clipped()
            .accessibilityHidden(true)
    }
}

/// The words over the picture. Tapping anywhere in the open picture opens the event.
struct NextEvent: View {
    let show: Show

    var body: some View {
        Button {} label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(show.countdown ?? "").font(.subhead(.semibold))
                Text(show.title).font(.heading(30, relativeTo: .title))
                Text("\(show.date) at \(show.venue)").font(.subhead()).opacity(0.9)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

/// Four icons on clear glass, with the add button on its own at the right.
struct BottomBar: View {
    let add: () -> Void
    @State var selection = 0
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

            Button(action: add) {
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
