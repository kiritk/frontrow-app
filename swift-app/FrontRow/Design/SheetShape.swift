import SwiftUI

/// Rounds the top corners of the light area that sits over the blue header. It
/// reaches past the bottom edge, so scrolling content isn't cut off above the
/// home indicator.
struct SheetShape: Shape {
    nonisolated func path(in rect: CGRect) -> Path {
        let tall = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height + 300)
        return UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
            .path(in: tall)
    }
}
