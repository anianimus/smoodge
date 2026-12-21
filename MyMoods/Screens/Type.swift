import SwiftUI

/// Every text style in the app: Familjen Grotesk, scaled with Dynamic Type.
struct TypeStyle: Sendable {
    enum Weight: String, CaseIterable, Sendable {
        case regular = "FamiljenGrotesk-Regular"
        case medium = "FamiljenGroteskRoman-Medium"
        case semibold = "FamiljenGroteskRoman-SemiBold"
        case bold = "FamiljenGroteskRoman-Bold"
    }

    let size: CGFloat
    let lineHeight: CGFloat
    let weight: Weight
    var tracking: CGFloat = 0
    let relativeTo: Font.TextStyle

    var font: Font { .custom(weight.rawValue, size: size, relativeTo: relativeTo) }

    static let phrase = TypeStyle(size: 42, lineHeight: 42, weight: .bold, tracking: -0.04, relativeTo: .largeTitle)
    static let big = TypeStyle(size: 34, lineHeight: 36, weight: .bold, tracking: -0.035, relativeTo: .largeTitle)
    static let wideCell = TypeStyle(size: 20, lineHeight: 22, weight: .bold, tracking: -0.025, relativeTo: .title3)
    static let cell = TypeStyle(size: 14, lineHeight: 17, weight: .semibold, tracking: -0.005, relativeTo: .subheadline)
    static let button = TypeStyle(size: 18, lineHeight: 22, weight: .semibold, relativeTo: .body)
    static let smallButton = TypeStyle(size: 17, lineHeight: 22, weight: .semibold, relativeTo: .body)
    static let pill = TypeStyle(size: 16, lineHeight: 20, weight: .semibold, relativeTo: .callout)
    static let label = TypeStyle(size: 17, lineHeight: 22, weight: .semibold, relativeTo: .body)
    static let note = TypeStyle(size: 17, lineHeight: 24, weight: .regular, relativeTo: .body)
    static let sub = TypeStyle(size: 16, lineHeight: 20, weight: .regular, relativeTo: .callout)
    static let when = TypeStyle(size: 16, lineHeight: 20, weight: .medium, relativeTo: .callout)
    static let tab = TypeStyle(size: 12, lineHeight: 15, weight: .medium, relativeTo: .caption)
    static let wheel = TypeStyle(size: 24, lineHeight: 28, weight: .bold, tracking: -0.02, relativeTo: .body)
    static let chipDay = TypeStyle(size: 13, lineHeight: 16, weight: .medium, relativeTo: .footnote)
    static let chipNumber = TypeStyle(size: 18, lineHeight: 20, weight: .bold, tracking: -0.02, relativeTo: .body)
}

extension View {
    func type(_ style: TypeStyle) -> some View {
        font(style.font).tracking(style.size * style.tracking)
    }
}

/// A short title with the design's tight line height and evenly balanced lines, which `Text` cannot do.
/// A word wider than the screen shrinks instead of breaking. Words joined by a no-break space count as one.
struct TitleText: View {
    let text: String
    let style: TypeStyle
    var centered = false
    @ScaledMetric private var scale: CGFloat

    init(_ text: String, _ style: TypeStyle, centered: Bool = false) {
        self.text = text
        self.style = style
        self.centered = centered
        _scale = ScaledMetric(wrappedValue: 1, relativeTo: style.relativeTo)
    }

    var body: some View {
        BalancedWords(lineHeight: style.lineHeight * scale,
                      space: style.size * scale * (0.2 + style.tracking), centered: centered) {
            ForEach(Array(text.split(separator: " ").enumerated()), id: \.offset) { _, word in
                Text(word)
                    .font(style.font)
                    .tracking(style.size * scale * style.tracking)
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
            }
        }
        .accessibilityRepresentation { Text(text.replacing("\u{A0}", with: " ")) }
    }
}

private struct BalancedWords: Layout {
    let lineHeight: CGFloat
    let space: CGFloat
    let centered: Bool

    private typealias Line = (range: Range<Int>, width: CGFloat)

    private func lines(_ widths: [CGFloat], within limit: CGFloat) -> [Line] {
        var lines: [Line] = []
        for (index, width) in widths.enumerated() {
            if let last = lines.last, last.width + space + width <= limit + 0.5 {
                lines[lines.count - 1] = (last.range.lowerBound..<index + 1, last.width + space + width)
            } else {
                lines.append((index..<index + 1, width))
            }
        }
        return lines
    }

    /// Wraps into as few lines as fit, then narrows them until they are about equally long.
    private func balanced(_ subviews: Subviews, width: CGFloat) -> (lines: [Line], widths: [CGFloat]) {
        let widths = subviews.map { min($0.sizeThatFits(.unspecified).width, width) }
        var best = lines(widths, within: width)
        guard best.count > 1 else { return (best, widths) }
        var limit = best.map(\.width).max() ?? 0
        while true {
            let next = lines(widths, within: limit - 1)
            guard next.count == best.count, let widest = next.map(\.width).max(), widest < limit else { break }
            best = next
            limit = widest
        }
        return (best, widths)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = balanced(subviews, width: proposal.width ?? .infinity).lines
        return CGSize(width: result.map(\.width).max() ?? 0, height: CGFloat(result.count) * lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let (lines, widths) = balanced(subviews, width: bounds.width)
        for (row, line) in lines.enumerated() {
            var x = bounds.minX + (centered ? (bounds.width - line.width) / 2 : 0)
            let y = bounds.minY + (CGFloat(row) + 0.5) * lineHeight
            for index in line.range {
                subviews[index].place(at: CGPoint(x: x, y: y), anchor: .leading,
                                      proposal: ProposedViewSize(width: widths[index] + 0.5, height: nil))
                x += widths[index] + space
            }
        }
    }
}
