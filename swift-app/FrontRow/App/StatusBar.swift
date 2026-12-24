import SwiftUI

/// Tells the clock and battery icons whether they sit on something dark.
@Observable
final class StatusBar {
    /// The Events tab has navy or artwork at the top. The others are light.
    var isOnEventsTab = true
    /// An event page has scrolled its artwork out from under the status bar.
    var isPastArtwork = false

    var style: UIStatusBarStyle {
        isOnEventsTab && !isPastArtwork ? .lightContent : .darkContent
    }
}

/// Hosts the whole app and applies `StatusBar`.
final class RootController<Content: View>: UIHostingController<Content> {
    private let statusBar: StatusBar

    init(rootView: Content, statusBar: StatusBar) {
        self.statusBar = statusBar
        super.init(rootView: rootView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Not used") }

    override var preferredStatusBarStyle: UIStatusBarStyle { statusBar.style }

    // Navigation stacks inside the app would otherwise choose the style.
    override var childForStatusBarStyle: UIViewController? { nil }

    // UIKit calls this again whenever an observed value read here changes.
    override func updateProperties() {
        super.updateProperties()
        _ = statusBar.style
        UIView.animate(withDuration: 0.2) { self.setNeedsStatusBarAppearanceUpdate() }
    }
}
