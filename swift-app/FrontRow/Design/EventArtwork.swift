import SwiftUI

/// Original card art, drawn in code so it stays sharp at every size and needs
/// no licensed photos. A person's own photo will take its place when they add one.
struct EventArtwork: View {
    let event: Event

    var body: some View {
        Group {
            if let away = event.awayTeam, let home = event.homeTeam {
                MatchupArt(away: away, home: home)
            } else {
                switch event.type {
                case .concert: ConcertArt()
                case .theater: TheaterArt()
                case .comedy: ComedyArt()
                case .landmark: LandmarkArt()
                case .other: LightsArt(colors: [0xF2A65A, 0xC8553D, 0x4D2A1F])
                case .sports:
                    switch event.sport {
                    case .nba: CourtArt(kind: .basketball)
                    case .tennis: CourtArt(kind: .tennis)
                    case .soccer: CourtArt(kind: .soccer)
                    default: LightsArt(colors: [0xE4572E, 0x900010, 0x2B0508])
                    }
                }
            }
        }
        .clipped()
        .accessibilityHidden(true)
    }
}

/// Two team colors meeting on a slant, with each team's abbreviation.
private struct MatchupArt: View {
    let away: Team
    let home: Team

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let letters = min(size.height * 0.62, size.width * 0.3)
            ZStack {
                home.color
                Slant().fill(away.color)
                Slant().stroke(.white.opacity(0.9), lineWidth: 3)
                HStack(spacing: 0) {
                    code(away, letters).frame(width: size.width * 0.46)
                    code(home, letters).frame(width: size.width * 0.44)
                    Spacer(minLength: 0)
                }
                .frame(height: size.height)
            }
        }
    }

    private func code(_ team: Team, _ size: CGFloat) -> some View {
        Text(team.abbreviation)
            .font(.custom("Outfit-SemiBold", fixedSize: size))
            .tracking(-size * 0.04)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .foregroundStyle(.white.opacity(0.22))
            .padding(.horizontal, 10)
    }

    private struct Slant: Shape {
        nonisolated func path(in rect: CGRect) -> Path {
            let middle = rect.width * 0.46
            let lean = rect.height * 0.18
            return Path { path in
                // Drawn past the edges so only the slanted side shows a line.
                path.move(to: CGPoint(x: -10, y: -10))
                path.addLine(to: CGPoint(x: middle + lean, y: -10))
                path.addLine(to: CGPoint(x: middle - lean, y: rect.height + 10))
                path.addLine(to: CGPoint(x: -10, y: rect.height + 10))
                path.closeSubpath()
            }
        }
    }
}

/// Spotlights over a crowd.
private struct ConcertArt: View {
    var body: some View {
        Canvas { context, size in
            context.fill(size, vertical: [0x1B0B3B, 0x6A1B9A, 0xE0457B])
            let beams: [(x: CGFloat, end: CGFloat, color: UInt32)] = [
                (0.18, 0.42, 0x7FD8FF), (0.38, 0.1, 0xFF8AD8), (0.6, 0.85, 0x9C8CFF), (0.82, 0.5, 0xFFD27F),
            ]
            context.blendMode = .screen
            for beam in beams {
                let top = CGPoint(x: size.width * beam.x, y: -8)
                let spread = size.width * 0.13
                let end = size.width * beam.end
                let path = Path { path in
                    path.move(to: top)
                    path.addLine(to: CGPoint(x: end - spread, y: size.height))
                    path.addLine(to: CGPoint(x: end + spread, y: size.height))
                    path.closeSubpath()
                }
                context.fill(path, with: .linearGradient(
                    Gradient(colors: [Color(hex: beam.color).opacity(0.75), .clear]),
                    startPoint: top, endPoint: CGPoint(x: end, y: size.height)
                ))
            }
            context.blendMode = .normal
            for row in 0..<2 {
                let radius = size.height * (row == 0 ? 0.06 : 0.085)
                let base = size.height * (row == 0 ? 0.84 : 0.97)
                var crowd = Path()
                var x = -radius
                var index = row
                while x < size.width + radius {
                    let lift = CGFloat((index * 7) % 5) * radius * 0.22
                    crowd.addEllipse(in: CGRect(x: x, y: base - lift - radius, width: radius * 2, height: radius * 2))
                    crowd.addRoundedRect(
                        in: CGRect(x: x - radius * 0.7, y: base - lift + radius * 1.15,
                                   width: radius * 3.4, height: size.height),
                        cornerSize: CGSize(width: radius * 1.4, height: radius * 1.4)
                    )
                    x += radius * 3.1
                    index += 1
                }
                context.fill(crowd, with: .color(Color(hex: row == 0 ? 0x3A1258 : 0x16072B)))
            }
        }
    }
}

/// Curtains drawn back from a lit stage.
private struct TheaterArt: View {
    var body: some View {
        Canvas { context, size in
            context.fill(size, vertical: [0x0F1B38, 0x2F4B8F, 0xE9A23B])
            context.fill(
                Path(ellipseIn: CGRect(x: size.width * 0.2, y: size.height * 0.68,
                                       width: size.width * 0.6, height: size.height * 0.5)),
                with: .color(Color(hex: 0xFFE3A3).opacity(0.8))
            )
            let folds = 5
            for side in 0..<2 {
                for fold in (0..<folds).reversed() {
                    let reach = size.width * 0.34 * CGFloat(fold + 1) / CGFloat(folds)
                    let gather = reach * 0.62
                    func x(_ value: CGFloat) -> CGFloat { side == 0 ? value : size.width - value }
                    let curtain = Path { path in
                        path.move(to: CGPoint(x: x(0), y: 0))
                        path.addLine(to: CGPoint(x: x(reach * 1.25), y: 0))
                        path.addQuadCurve(
                            to: CGPoint(x: x(gather), y: size.height),
                            control: CGPoint(x: x(reach * 1.15), y: size.height * 0.62)
                        )
                        path.addLine(to: CGPoint(x: x(0), y: size.height))
                        path.closeSubpath()
                    }
                    context.fill(curtain, with: .color(Color(hex: fold.isMultiple(of: 2) ? 0xA3172E : 0x7A0F22)))
                }
            }
            let scallops = 7
            let width = size.width / CGFloat(scallops)
            for index in 0..<scallops {
                let rect = CGRect(x: CGFloat(index) * width, y: -size.height * 0.14,
                                  width: width, height: size.height * 0.28)
                context.fill(Path(ellipseIn: rect), with: .color(Color(hex: index.isMultiple(of: 2) ? 0xB81D36 : 0x8E142A)))
            }
        }
    }
}

/// A brick wall caught in a spotlight.
private struct ComedyArt: View {
    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0x4A1712)))
            let height = max(14, size.height / 10)
            let width = height * 2.6
            var row = 0
            var y: CGFloat = 0
            while y < size.height {
                var x = row.isMultiple(of: 2) ? 0 : -width / 2
                var column = 0
                while x < size.width {
                    let shade: UInt32 = [0x9C3B2A, 0x8A3224, 0xA9452F][(row * 2 + column) % 3]
                    let brick = CGRect(x: x + 1.5, y: y + 1.5, width: width - 3, height: height - 3)
                    context.fill(Path(roundedRect: brick, cornerRadius: 2), with: .color(Color(hex: shade)))
                    x += width
                    column += 1
                }
                y += height
                row += 1
            }
            let center = CGPoint(x: size.width * 0.62, y: size.height * 0.45)
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .radialGradient(
                Gradient(stops: [
                    .init(color: Color(hex: 0xFFE9B8).opacity(0.75), location: 0),
                    .init(color: Color(hex: 0xFFC46B).opacity(0.25), location: 0.45),
                    .init(color: .black.opacity(0.6), location: 1),
                ]),
                center: center, startRadius: 0, endRadius: size.width * 0.55
            ))
        }
    }
}

/// Layered hills at sunset.
private struct LandmarkArt: View {
    var body: some View {
        Canvas { context, size in
            context.fill(size, vertical: [0x2B4C7E, 0xF08A5D, 0xFFD19A])
            let sun = size.height * 0.38
            context.fill(
                Path(ellipseIn: CGRect(x: size.width * 0.6, y: size.height * 0.2, width: sun, height: sun)),
                with: .color(Color(hex: 0xFFF1CF))
            )
            let hills: [(base: CGFloat, swell: CGFloat, phase: CGFloat, color: UInt32)] = [
                (0.58, 0.1, 0.4, 0xB5606B), (0.7, 0.08, 2.1, 0x6E4568), (0.84, 0.07, 4.0, 0x33304F),
            ]
            for hill in hills {
                let path = Path { path in
                    path.move(to: CGPoint(x: 0, y: size.height))
                    for step in 0...40 {
                        let fraction = CGFloat(step) / 40
                        let wave = sin(fraction * 6 + hill.phase) + 0.4 * sin(fraction * 13 + hill.phase)
                        path.addLine(to: CGPoint(x: fraction * size.width,
                                                 y: size.height * (hill.base + hill.swell * wave)))
                    }
                    path.addLine(to: CGPoint(x: size.width, y: size.height))
                    path.closeSubpath()
                }
                context.fill(path, with: .color(Color(hex: hill.color)))
            }
        }
    }
}

/// A court or pitch seen from above.
private struct CourtArt: View {
    enum Kind { case basketball, tennis, soccer }
    let kind: Kind

    var body: some View {
        Canvas { context, size in
            let colors: [UInt32] = switch kind {
            case .basketball: [0xE0A15E, 0xD3914C]
            case .tennis: [0x2C6E8F, 0x2C6E8F]
            case .soccer: [0x2F9E58, 0x278A4B]
            }
            let stripes = kind == .basketball ? 14 : 8
            for index in 0..<stripes {
                let width = size.width / CGFloat(stripes)
                context.fill(
                    Path(CGRect(x: CGFloat(index) * width, y: 0, width: width + 1, height: size.height)),
                    with: .color(Color(hex: colors[index % 2]))
                )
            }
            let line = StrokeStyle(lineWidth: max(2, size.height * 0.014))
            let white = GraphicsContext.Shading.color(.white.opacity(0.85))
            let middle = CGPoint(x: size.width * 0.56, y: size.height / 2)
            func circle(_ center: CGPoint, _ radius: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius,
                                       width: radius * 2, height: radius * 2))
            }
            switch kind {
            case .basketball:
                let lane = CGRect(x: size.width - size.height * 0.75, y: size.height * 0.28,
                                  width: size.height * 0.8, height: size.height * 0.44)
                context.fill(Path(lane), with: .color(Color(hex: 0xA8431F)))
                context.stroke(Path(lane), with: white, style: line)
                context.stroke(circle(CGPoint(x: lane.minX, y: middle.y), size.height * 0.22), with: white, style: line)
                context.stroke(circle(CGPoint(x: size.width, y: middle.y), size.height * 1.05), with: white, style: line)
            case .tennis:
                let court = CGRect(x: size.width * 0.08, y: size.height * 0.12,
                                   width: size.width * 0.96, height: size.height * 0.76)
                context.fill(Path(court), with: .color(Color(hex: 0x3F8F5B)))
                context.stroke(Path(court), with: white, style: line)
                let inner = court.insetBy(dx: 0, dy: court.height * 0.14)
                context.stroke(Path(inner), with: white, style: line)
                context.stroke(Path { path in
                    path.move(to: CGPoint(x: middle.x, y: 0))
                    path.addLine(to: CGPoint(x: middle.x, y: size.height))
                    path.move(to: CGPoint(x: size.width * 0.3, y: inner.minY))
                    path.addLine(to: CGPoint(x: size.width * 0.3, y: inner.maxY))
                    path.move(to: CGPoint(x: size.width * 0.3, y: middle.y))
                    path.addLine(to: CGPoint(x: size.width, y: middle.y))
                }, with: white, style: line)
            case .soccer:
                context.stroke(circle(middle, size.height * 0.32), with: white, style: line)
                context.fill(circle(middle, size.height * 0.025), with: white)
                context.stroke(Path { path in
                    path.move(to: CGPoint(x: middle.x, y: 0))
                    path.addLine(to: CGPoint(x: middle.x, y: size.height))
                }, with: white, style: line)
            }
        }
    }
}

/// Out-of-focus lights, for events with no better match.
private struct LightsArt: View {
    let colors: [UInt32]

    var body: some View {
        Canvas { context, size in
            context.fill(size, vertical: colors.reversed())
            context.blendMode = .screen
            for index in 0..<16 {
                let x = CGFloat((index * 37) % 100) / 100 * size.width
                let y = CGFloat((index * 53) % 80) / 100 * size.height
                let radius = size.height * (0.06 + CGFloat((index * 29) % 10) / 90)
                let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                context.fill(Path(ellipseIn: rect), with: .color(Color(hex: 0xFFD9A0).opacity(0.28)))
            }
        }
    }
}

private extension GraphicsContext {
    func fill(_ size: CGSize, vertical colors: [UInt32]) {
        fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(
            Gradient(colors: colors.map { Color(hex: $0) }),
            startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)
        ))
    }
}
