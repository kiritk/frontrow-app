import SwiftUI

/// How each kind of event looks: tint and title lettering.
extension Event {
    var tint: Color {
        if let homeTeam, awayTeam != nil { return homeTeam.color.mix(with: .black, by: 0.35) }
        return switch type {
        case .concert: Color(hex: 0x4C1D90)
        case .theater: Color(hex: 0x223766)
        case .comedy: Color(hex: 0x3D0A0A)
        case .landmark: Color(hex: 0x2D2B28)
        case .other: Color(hex: 0x4D2A1F)
        case .sports:
            switch sport {
            case .nfl: Color(hex: 0x4A2A5A)
            case .mlb: Color(hex: 0x8D2222)
            case .nba: Color(hex: 0x69301D)
            case .soccer: Color(hex: 0x22698D)
            case .tennis: Color(hex: 0x228D40)
            default: Color(hex: 0x900010)
            }
        }
    }

    func titleFont(size: CGFloat) -> Font {
        let name = switch type {
        case .concert: "Audiowide-Regular"
        case .theater: "Limelight-Regular"
        case .comedy: "Modak"
        case .landmark: "Iceland-Regular"
        case .other: "Zain-Regular"
        case .sports: "Outfit-Regular"
        }
        return .custom(name, size: size, relativeTo: .title2)
    }

    /// Display fonts for these types are drawn for capitals.
    var titleCase: Text.Case? {
        switch type {
        case .concert, .theater, .landmark: .uppercase
        default: nil
        }
    }
}

extension Team {
    var color: Color {
        Color(hex: UInt32(primaryColor.dropFirst(), radix: 16) ?? 0x1E3A5F)
    }
}
