import SwiftUI

/// A day as a capsule in the color of its mood, for the day row and the calendar.
struct DayChip: View {
    let day: DayKey
    let entry: Entry?
    let isBlack: Bool
    let today: DayKey
    let words: DayWords
    let names: MoodNames
    /// The width in the calendar, where the column already tells the weekday.
    var column: CGFloat?
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    /// The height of a chip without its weekday.
    static func height(scale: CGFloat) -> CGFloat { 8 + 20 * max(1, scale) + 34 + 6 }

    var body: some View {
        let size = max(1, scale)
        Button(action: action) {
            VStack(spacing: 0) {
                if column == nil {
                    Text(words.shortWeekday(day))
                        .type(.chipDay)
                        .frame(height: 16 * size)
                }
                Text(day.dayOfMonth, format: .number.grouping(.never))
                    .type(.chipNumber)
                    .frame(height: 20 * size)
                picture
                    .frame(width: 34, height: 34)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.top, 8)
            .padding(.bottom, 6)
            .frame(width: column ?? 52 * size)
            .foregroundStyle(isBlack ? .white : .black)
            .background(background, in: Capsule(style: .circular))
            .overlay {
                if entry == nil, !isBlack { Capsule(style: .circular).strokeBorder(Color.line, lineWidth: 1.5) }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("\(words.full(day, today: today)), \((entry?.mood).map(names.spokenLabel) ?? "not logged")")
    }

    private var background: Color {
        isBlack ? .black : entry?.mood.color ?? .white
    }

    @ViewBuilder private var picture: some View {
        if let entry {
            if isBlack {
                CharacterView(mood: entry.mood, color: entry.mood.color)
            } else {
                FaceView(mood: entry.mood)
            }
        } else {
            Circle()
                .strokeBorder(isBlack ? .white : Color.line, lineWidth: 2)
                .frame(width: 20, height: 20)
        }
    }
}
