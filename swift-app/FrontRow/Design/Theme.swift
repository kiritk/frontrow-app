import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }

    static let navy = Color(hex: 0x1E3A5F)
    static let paper = Color(hex: 0xF4F2ED)
    static let secondaryInk = Color(hex: 0x5A6476)
    static let chipBorder = Color(hex: 0xD9D4C8)
}

extension ShapeStyle where Self == LinearGradient {
    static var headerBlue: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(hex: 0x132A4A), location: 0),
                .init(color: Color(hex: 0x1E3A5F), location: 0.55),
                .init(color: Color(hex: 0x2A5289), location: 1),
            ],
            startPoint: .top, endPoint: .bottom
        )
    }
}

extension Font {
    enum OutfitWeight: String {
        case regular = "Outfit-Regular"
        case medium = "Outfit-Medium"
        case semibold = "Outfit-SemiBold"
    }

    /// The app's text font. It grows with the reader's text size setting.
    static func outfit(
        _ size: CGFloat, _ weight: OutfitWeight = .regular, relativeTo style: TextStyle = .body
    ) -> Font {
        .custom(weight.rawValue, size: size, relativeTo: style)
    }

    static func wordmark(_ size: CGFloat) -> Font {
        .custom("InstrumentSerif-Italic", size: size, relativeTo: .title)
    }
}

extension Animation {
    /// One spring for state changes, so the whole app moves the same way.
    static let frontRow = Animation.snappy(duration: 0.32)
}
