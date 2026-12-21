import SwiftUI

/// The far end of a character's move between screens, in global coordinates.
struct Flight: Equatable {
    var block: CGRect
    var topRadius: CGFloat
    var bottomRadius: CGFloat
    var hero: CGRect
    var color: Color
    /// What the block fades from, when that is not its own color.
    var blockColor: Color?

    static let duration = 0.35
    static let animation = Animation.timingCurve(0.3, 0.9, 0.3, 1, duration: duration)

    /// Grows out of a small character, or shrinks into it.
    static func character(at frame: CGRect, color: Color) -> Flight {
        let side = min(frame.width, frame.height) * 0.3
        let dot = CGRect(x: frame.midX - side / 2, y: frame.midY - side / 2, width: side, height: side)
        return Flight(block: dot, topRadius: side / 2, bottomRadius: side / 2, hero: frame, color: color)
    }

    /// Grows out of a day in the calendar, with the picture where the chip shows it.
    @MainActor static func chip(at frame: CGRect, mood: Mood, isBlack: Bool) -> Flight {
        let picture = CGRect(x: frame.midX - 17, y: frame.maxY - 40, width: 34, height: 34)
        return Flight(block: frame, topRadius: frame.width / 2, bottomRadius: frame.width / 2,
                      hero: isBlack ? picture : FaceView(mood: mood).character(around: picture),
                      color: mood.color, blockColor: isBlack ? .black : nil)
    }
}

/// Where the moving pieces are on screen right now. Reading it never redraws anything.
@MainActor
final class StageFrames {
    var characters: [Mood: CGRect] = [:]
    var wideCell: CGRect?
    var noteBlock = CGRect.zero
    var noteHero = CGRect.zero

    func flight(to mood: Mood) -> Flight? {
        guard let frame = characters[mood] else { return nil }
        guard mood == .bestDayOfMyLife, let wideCell else { return .character(at: frame, color: mood.color) }
        return Flight(block: wideCell, topRadius: 24, bottomRadius: 24, hero: frame, color: .white)
    }

    var flightFromNote: Flight {
        Flight(block: noteBlock, topRadius: 0, bottomRadius: 32, hero: noteHero, color: .white)
    }
}

/// The color block behind a big character. At progress 0 it is at the far end of the flight, at 1 at home.
struct FlyingBlock: View {
    let color: Color
    var topRadius: CGFloat
    var bottomRadius: CGFloat
    let flight: Flight?
    let progress: CGFloat

    var body: some View {
        GeometryReader { geometry in
            let home = geometry.frame(in: .global)
            BlockShape(progress: progress,
                       far: flight?.block.offsetBy(dx: -home.minX, dy: -home.minY),
                       farRadii: (flight?.topRadius ?? 0, flight?.bottomRadius ?? 0),
                       radii: (topRadius, bottomRadius))
                .fill(progress == 0 ? flight?.blockColor ?? color : color)
        }
        .accessibilityHidden(true)
    }
}

private struct BlockShape: Shape {
    var progress: CGFloat
    let far: CGRect?
    let farRadii: (top: CGFloat, bottom: CGFloat)
    let radii: (top: CGFloat, bottom: CGFloat)

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let far = far ?? rect
        func mix(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * progress }
        let now = CGRect(x: mix(far.minX, rect.minX), y: mix(far.minY, rect.minY),
                         width: max(0, mix(far.width, rect.width)), height: max(0, mix(far.height, rect.height)))
        let top = mix(farRadii.top, radii.top), bottom = mix(farRadii.bottom, radii.bottom)
        return UnevenRoundedRectangle(topLeadingRadius: top, bottomLeadingRadius: bottom,
                                      bottomTrailingRadius: bottom, topTrailingRadius: top, style: .circular)
            .path(in: now)
    }
}

/// The big white character of a color block, moving together with it.
struct FlyingHero: View {
    let mood: Mood
    let flight: Flight?
    let progress: CGFloat
    var onFrame: (CGRect) -> Void = { _ in }

    var body: some View {
        GeometryReader { geometry in
            let home = geometry.frame(in: .global)
            let side = max(0, min(home.width, home.height))
            let away = progress == 0 ? flight : nil
            CharacterView(mood: mood, color: away?.color ?? .white)
                .frame(width: side, height: side)
                .scaleEffect(away.map { side > 0 ? min($0.hero.width, $0.hero.height) / side : 1 } ?? 1)
                .offset(x: (away?.hero.midX ?? home.midX) - home.midX, y: (away?.hero.midY ?? home.midY) - home.midY)
                .position(x: home.width / 2, y: home.height / 2)
                .opacity(side < 64 ? 0 : 1)
        }
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { onFrame($0) }
    }
}
