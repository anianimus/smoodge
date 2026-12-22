import SwiftUI

/// A character: a silhouette in the body color with a face on top, both made of vector layers.
struct CharacterArt: Sendable {
    enum Ink: Sendable { case body, black, white }

    struct Layer: Sendable {
        let path: Path
        let fill: Ink?
        let stroke: Ink?
        let width: CGFloat

        init(fill: Ink? = nil, stroke: Ink? = nil, width: CGFloat = 0, turned degrees: Double = 0,
             _ draw: (inout Path) -> Void) {
            var path = Path()
            draw(&path)
            let turn = CGAffineTransform(translationX: 50, y: 50)
                .rotated(by: degrees * .pi / 180)
                .translatedBy(x: -50, y: -50)
            self.path = path.applying(turn)
            self.fill = fill
            self.stroke = stroke
            self.width = width
        }
    }

    let body: [Layer]
    let face: [Layer]

    static func of(_ mood: Mood) -> CharacterArt {
        switch mood {
        case .absoluteDisaster: mood0
        case .everythingWentWrong: mood1
        case .barelyGotThrough: mood2
        case .heavyDay: mood3
        case .lostInMyThoughts: mood4
        case .normalDay: mood5
        case .calmAndSteady: mood6
        case .productiveDay: mood7
        case .reallyGoodDay: mood8
        case .wonderfulDay: mood9
        case .bestDayOfMyLife: mood10
        }
    }
}

/// Short names that keep the drawings readable.
extension Path {
    mutating func move(_ x: CGFloat, _ y: CGFloat) { move(to: CGPoint(x: x, y: y)) }
    mutating func line(_ x: CGFloat, _ y: CGFloat) { addLine(to: CGPoint(x: x, y: y)) }
    mutating func quad(_ cx: CGFloat, _ cy: CGFloat, _ x: CGFloat, _ y: CGFloat) {
        addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: cx, y: cy))
    }
    mutating func curve(_ ax: CGFloat, _ ay: CGFloat, _ bx: CGFloat, _ by: CGFloat, _ x: CGFloat, _ y: CGFloat) {
        addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: ax, y: ay), control2: CGPoint(x: bx, y: by))
    }
    mutating func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) {
        addEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
    }
    mutating func pill(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) {
        let radius = min(width, height) / 2
        addRoundedRect(in: CGRect(x: x, y: y, width: width, height: height),
                       cornerSize: CGSize(width: radius, height: radius), style: .circular)
    }

    /// A circle whose edge swings `depth` in and out `count` times, starting with a crest at the top.
    mutating func wave(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, depth: CGFloat, count: Int) {
        let steps = count * 4
        let step = 2 * CGFloat.pi / CGFloat(steps)
        /// A place on the edge and how far its curve handles reach.
        func edge(_ index: Int) -> (point: CGPoint, handle: CGVector) {
            let angle = CGFloat(index) * step - .pi / 2
            let swing = CGFloat(index) * step * CGFloat(count)
            let reach = radius + depth * cos(swing)
            let slope = -depth * CGFloat(count) * sin(swing)
            return (CGPoint(x: x + reach * cos(angle), y: y + reach * sin(angle)),
                    CGVector(dx: (slope * cos(angle) - reach * sin(angle)) * step / 3,
                             dy: (slope * sin(angle) + reach * cos(angle)) * step / 3))
        }
        move(to: edge(0).point)
        for index in 0..<steps {
            let from = edge(index), to = edge(index + 1)
            curve(from.point.x + from.handle.dx, from.point.y + from.handle.dy,
                  to.point.x - to.handle.dx, to.point.y - to.handle.dy, to.point.x, to.point.y)
        }
        closeSubpath()
    }
}
