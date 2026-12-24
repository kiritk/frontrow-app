import SwiftUI

/// A rounded ticket with a half-circle bitten out of the top and bottom edge
/// where the stub tears off. The notches are real holes, so the shadow follows
/// them and any background shows through.
struct TicketShape: Shape {
    var stubWidth: CGFloat = Self.stubWidth
    var notchRadius: CGFloat = Self.notchRadius
    var cornerRadius: CGFloat = 18

    nonisolated static let stubWidth: CGFloat = 44
    nonisolated static let notchRadius: CGFloat = 10

    nonisolated func path(in rect: CGRect) -> Path {
        let card = Path(roundedRect: rect, cornerRadius: cornerRadius, style: .continuous)
        var notches = Path()
        for y in [rect.minY, rect.maxY] {
            notches.addEllipse(in: CGRect(
                x: rect.maxX - stubWidth - notchRadius, y: y - notchRadius,
                width: notchRadius * 2, height: notchRadius * 2
            ))
        }
        return card.subtracting(notches)
    }
}

/// The dashed line between the two notches.
struct TearLine: Shape {
    var stubWidth: CGFloat = TicketShape.stubWidth

    nonisolated func path(in rect: CGRect) -> Path {
        let x = rect.maxX - stubWidth
        let inset = TicketShape.notchRadius + 3
        return Path { path in
            path.move(to: CGPoint(x: x, y: rect.minY + inset))
            path.addLine(to: CGPoint(x: x, y: rect.maxY - inset))
        }
    }
}
