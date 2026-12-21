import CoreGraphics

/// Where each character's color is on the color bar. The shown one is wide enough for its face.
struct MoodBar {
    static let gap: CGFloat = 4
    static let wide: CGFloat = 68

    let width: CGFloat

    private var narrow: CGFloat {
        let others = CGFloat(Mood.allCases.count - 1)
        return max(0, (width - Self.wide - others * Self.gap) / others)
    }

    /// Between two moods, both share the extra width, so the bar always fills its space.
    func width(of mood: Mood, at position: CGFloat) -> CGFloat {
        let position = min(max(position, 0), CGFloat(Mood.allCases.count - 1))
        return narrow + (Self.wide - narrow) * max(0, 1 - abs(CGFloat(mood.rawValue) - position))
    }

    /// The color under a finger. Each half of a gap belongs to the color beside it.
    func mood(at x: CGFloat, shown: Mood) -> Mood {
        let step = narrow + Self.gap
        let start = CGFloat(shown.rawValue) * step - Self.gap / 2
        let end = start + Self.wide + Self.gap
        let steps = x < start ? (x - start) / step : x >= end ? (x - end) / step + 1 : 0
        return .nearest(to: CGFloat(shown.rawValue) + steps.rounded(.down))
    }
}
