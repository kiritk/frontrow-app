import SwiftUI

struct ProfileView: View {
    private enum Page: Hashable { case edit, about, createAccount, signIn }
    private enum Confirmation { case signOut, deleteAccount }

    @Environment(Session.self) private var session
    @Environment(EventStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var path: [Page] = []
    @State private var confirmation: Confirmation?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 14) {
                    switch session.user {
                    case .member(let name):
                        MemberTicket(name: name, events: store.events)
                        BackupRow(status: session.backup)
                        links
                        accountActions
                    case .guest:
                        GuestCard(
                            eventCount: store.events.count,
                            onCreate: { path.append(.createAccount) },
                            onSignIn: { path.append(.signIn) }
                        )
                        links
                    }
                }
                .padding(16)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Color.paper)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                if session.user != .guest {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { path.append(.edit) }
                    }
                }
            }
            .navigationDestination(for: Page.self) { page in
                switch page {
                case .about: AboutView()
                case .edit: NotBuiltYet(title: "Edit profile", systemImage: "hammer")
                case .createAccount: NotBuiltYet(title: "Create account", systemImage: "hammer")
                case .signIn: NotBuiltYet(title: "Sign in", systemImage: "hammer")
                }
            }
        }
        .tint(.navy)
    }

    private var links: some View {
        RowGroup {
            ProfileRow(title: "Send feedback", systemImage: "bubble.left") {
                openURL(URL(string: "https://forms.gle/UbZbZCvWLyHw4NXz5")!, prefersInApp: true)
            }
            RowDivider()
            ProfileRow(title: "About Front Row", systemImage: "info.circle") { path.append(.about) }
            RowDivider()
            ProfileRow(title: "Privacy policy", systemImage: "lock") {
                openURL(URL(string: "https://www.front-row.app/privacy.html")!, prefersInApp: true)
            }
        }
    }

    private var accountActions: some View {
        VStack(spacing: 14) {
            RowGroup {
                ProfileRow(
                    title: "Sign out", systemImage: "rectangle.portrait.and.arrow.right", showsChevron: false
                ) { confirmation = .signOut }
            }
            .confirmationDialog("Sign out?", isPresented: isConfirming(.signOut), titleVisibility: .visible) {
                Button("Sign out") { session.signOut() }
            }
            Button("Delete account") { confirmation = .deleteAccount }
                .font(.outfit(15, .medium, relativeTo: .subheadline))
                .foregroundStyle(Color(hex: 0xA3262A))
                .frame(minHeight: 44)
                .confirmationDialog(
                    "Delete your account?", isPresented: isConfirming(.deleteAccount), titleVisibility: .visible
                ) {
                    Button("Delete account", role: .destructive) { session.signOut() }
                } message: {
                    Text("This permanently deletes your account, events and photos.")
                }
        }
    }

    private func isConfirming(_ kind: Confirmation) -> Binding<Bool> {
        Binding(get: { confirmation == kind }, set: { if !$0 { confirmation = nil } })
    }
}

/// The member's name and event count on a ticket.
private struct MemberTicket: View {
    let name: String
    let events: [Event]

    private let stub: CGFloat = 92
    @ScaledMetric(relativeTo: .title2) private var height = 136

    var body: some View {
        HStack(spacing: 0) {
            HStack(spacing: 14) {
                Text(name.prefix(1).uppercased())
                    .font(.outfit(28, .semibold, relativeTo: .title))
                    .foregroundStyle(Color.navy)
                    .frame(width: 68, height: 68)
                    .background(Color.paper, in: .circle)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.outfit(25, .semibold, relativeTo: .title2))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    if let first = events.map(\.day).min() {
                        Text("First event in \(String(first.year))")
                            .font(.outfit(14, relativeTo: .subheadline))
                            .opacity(0.84)
                    }
                }
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
            EventCount(count: events.count, size: 34).frame(width: stub)
        }
        .foregroundStyle(.white)
        .frame(height: height)
        .background(.headerBlue)
        .overlay {
            TearLine(stubWidth: stub)
                .stroke(.white.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
        }
        .clipShape(TicketShape(stubWidth: stub))
        .accessibilityElement(children: .combine)
    }
}

/// An unprinted ticket for guests, with the reason to create an account.
private struct GuestCard: View {
    let eventCount: Int
    let onCreate: () -> Void
    let onSignIn: () -> Void

    private let stub: CGFloat = 84
    private let outline = Color(hex: 0xB9B09D)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ticket.padding([.horizontal, .top], 12)
            VStack(alignment: .leading, spacing: 5) {
                Text(headline)
                    .font(.outfit(20, .semibold, relativeTo: .title3))
                    .accessibilityAddTraits(.isHeader)
                Text("Create an account to back them up and see them on your other devices.")
                    .font(.outfit(15, relativeTo: .subheadline))
                    .foregroundStyle(Color.secondaryInk)
            }
            .padding(18)
            VStack(spacing: 4) {
                Button(action: onCreate) {
                    Text("Create account")
                        .font(.outfit(16, .semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.navy, in: .capsule)
                }
                .buttonStyle(PressableStyle())
                Button("I already have an account", action: onSignIn)
                    .font(.outfit(15, .semibold, relativeTo: .subheadline))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 10)
        }
        .foregroundStyle(Color.navy)
        .background(.white, in: .rect(cornerRadius: 18))
    }

    private var headline: String {
        switch eventCount {
        case 0: "Keep your events safe"
        case 1: "Don't lose your event"
        default: "Don't lose your \(eventCount) events"
        }
    }

    private var ticket: some View {
        HStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 42, weight: .ultraLight))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Guest").font(.outfit(21, .semibold, relativeTo: .title3))
                    Text("Only on this \(UIDevice.current.model)")
                        .font(.outfit(14, relativeTo: .subheadline))
                        .foregroundStyle(Color.secondaryInk)
                }
            }
            .padding(.leading, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            EventCount(count: eventCount, size: 30).frame(width: stub)
        }
        .frame(minHeight: 112)
        .background(Color(hex: 0xFBFAF7), in: .rect(cornerRadius: 14))
        .overlay {
            let dashes = StrokeStyle(lineWidth: 1.5, dash: [5, 4])
            RoundedRectangle(cornerRadius: 14).strokeBorder(outline, style: dashes)
            TearLine(stubWidth: stub).stroke(outline, style: dashes)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct EventCount: View {
    let count: Int
    let size: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            Text(count, format: .number)
                .font(.outfit(size, .semibold, relativeTo: .title))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(count == 1 ? "event" : "events")
                .font(.outfit(14, relativeTo: .subheadline))
                .opacity(0.84)
        }
    }
}

struct BackupRow: View {
    let status: BackupStatus

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(ink)
                .frame(width: 40, height: 40)
                .background(fill, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(status.title)
                    .font(.outfit(16, .semibold))
                    .foregroundStyle(Color.navy)
                Text(status.detail)
                    .font(.outfit(14, relativeTo: .subheadline))
                    .foregroundStyle(Color.secondaryInk)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 76)
        .background(.white, in: .rect(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }

    private var symbol: String {
        switch status {
        case .upToDate: "checkmark"
        case .uploading: "arrow.up"
        case .waiting: "clock"
        }
    }

    private var ink: Color {
        switch status {
        case .upToDate: Color(hex: 0x1D6B45)
        case .uploading: .navy
        case .waiting: Color(hex: 0x7A4B00)
        }
    }

    private var fill: Color {
        switch status {
        case .upToDate: Color(hex: 0xE3EFE8)
        case .uploading: Color(hex: 0xE9EDF3)
        case .waiting: Color(hex: 0xF6EBD6)
        }
    }
}

private struct RowGroup<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) { content }
            .background(.white)
            .clipShape(.rect(cornerRadius: 18))
    }
}

private struct RowDivider: View {
    var body: some View {
        Rectangle().fill(Color(hex: 0xECE8DF)).frame(height: 1).padding(.leading, 54)
    }
}

private struct ProfileRow: View {
    let title: String
    let systemImage: String
    var showsChevron = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.system(size: 18))
                    .frame(width: 24)
                Text(title).font(.outfit(16, .medium))
                Spacer()
                if showsChevron {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x8A8F98))
                }
            }
            .foregroundStyle(Color.navy)
            .padding(.horizontal, 16)
            .frame(minHeight: 54)
            .contentShape(.rect)
        }
        .buttonStyle(RowPressStyle())
    }

    private struct RowPressStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .background(configuration.isPressed ? Color(hex: 0xF1EFEA) : .clear)
        }
    }
}
