import SwiftUI

/// All eleven characters, best to worst.
struct MoodGrid: View {
    let current: Mood?
    let screen: ScreenSize
    /// How much of the screen the content above the grid takes.
    let top: CGFloat
    let frames: StageFrames
    let flyingMood: Mood?
    let onPick: (Mood) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var scale: CGFloat = 1

    private static let best = Mood.bestDayOfMyLife
    private static let rows: [[Mood]] = [
        [.reallyGoodDay, .productiveDay, .calmAndSteady],
        [.normalDay, .lostInMyThoughts, .heavyDay],
        [.barelyGotThrough, .everythingWentWrong, .absoluteDisaster],
    ]

    private var column: CGFloat { (screen.width - 40 - 16) / 3 }
    private var labelHeight: CGFloat { max(34, TypeStyle.cell.lineHeight * 2 * scale) }

    /// As big as lets four rows fit on the screen.
    private var side: CGFloat {
        let above = screen.contentTop + top
        let free = screen.height - above - max(screen.bottom, 12) - 8 - 30 - 4 * (labelHeight + 4)
        return min(max(56, free / 4), 100, column - 8)
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize { list } else { grid }
        }
        .padding(.horizontal, 20)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Pick the day, best to worst")
    }

    private var grid: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                bestCell.frame(width: column * 2 + 8, height: side + labelHeight + 4)
                cell(.wonderfulDay)
            }
            ForEach(Self.rows, id: \.self) { row in
                HStack(spacing: 8) { ForEach(row) { cell($0) } }
            }
        }
    }

    private var bestCell: some View {
        let picture = min(side + 24, 116)
        return button(Self.best, radius: 24) {
            HStack(spacing: 12) {
                drawing(Self.best, color: .white, side: picture)
                TitleText(Self.best.phrase, .wideCell)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.leading, 10)
            .padding(.trailing, 12)
            .frame(maxHeight: .infinity)
            .background(Self.best.color, in: .rect(cornerRadius: 24, style: .circular))
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frames.wideCell = $0 }
        }
    }

    private func cell(_ mood: Mood) -> some View {
        button(mood, radius: 20) {
            VStack(spacing: 4) {
                drawing(mood, color: mood.color, side: side)
                TitleText(mood.phrase, .cell, centered: true)
                    .frame(height: labelHeight, alignment: .top)
            }
            .frame(width: column)
        }
    }

    /// One character per line, for the largest text sizes.
    private var list: some View {
        VStack(spacing: 12) {
            ForEach(Mood.allCases.reversed()) { mood in
                button(mood, radius: 24) {
                    HStack(spacing: 16) {
                        drawing(mood, color: mood == Self.best ? .white : mood.color, side: 84)
                        TitleText(mood.phrase, .wideCell)
                        Spacer(minLength: 0)
                    }
                    .padding(10)
                    .background(mood == Self.best ? mood.color : .white, in: .rect(cornerRadius: 24, style: .circular))
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                        if mood == Self.best { frames.wideCell = $0 }
                    }
                }
            }
        }
    }

    private func drawing(_ mood: Mood, color: Color, side: CGFloat) -> some View {
        CharacterView(mood: mood, color: color)
            .frame(width: side, height: side)
            .opacity(flyingMood == mood ? 0 : 1)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frames.characters[mood] = $0 }
    }

    private func button(_ mood: Mood, radius: CGFloat, @ViewBuilder label: () -> some View) -> some View {
        Button { onPick(mood) } label: {
            label()
                .contentShape(.rect)
                .overlay {
                    if mood == current {
                        RoundedRectangle(cornerRadius: radius + 2, style: .circular)
                            .strokeBorder(.black, lineWidth: 2.5)
                            .padding(.horizontal, -3)
                            .padding(.vertical, -4)
                    }
                }
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(mood.spokenLabel)
        .accessibilityAddTraits(mood == current ? .isSelected : [])
        .accessibilityIdentifier("mood-\(mood.rawValue)")
    }
}
