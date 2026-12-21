import SwiftUI

/// The row of day chips, oldest on the left and today at the right end.
struct DayStrip: View {
    let diary: Diary
    let words: DayWords
    let onSelect: (DayKey) -> Void

    var body: some View {
        ScrollViewReader { reader in
            ScrollView(.horizontal) {
                LazyHStack(spacing: 6) {
                    ForEach(diary.days, id: \.self) { day in
                        DayChip(day: day, entry: diary.entries[day], isSelected: day == diary.selected,
                                today: diary.today, words: words) { onSelect(day) }
                    }
                }
                .padding(.vertical, 6)
            }
            .contentMargins(.horizontal, 20, for: .scrollContent)
            .scrollIndicators(.hidden)
            .defaultScrollAnchor(.trailing)
            .fixedSize(horizontal: false, vertical: true)
            .onAppear {
                if diary.selected != diary.today { reader.scrollTo(diary.selected, anchor: .center) }
            }
            .onChange(of: diary.selected) { _, day in
                if day == diary.today { reader.scrollTo(day, anchor: .trailing) }
            }
            .onChange(of: diary.today) {
                reader.scrollTo(diary.selected, anchor: diary.selected == diary.today ? .trailing : .center)
            }
        }
        // Chips stay a row of small targets, so their text stops growing at the first accessibility size.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Days")
    }
}

private struct DayChip: View {
    let day: DayKey
    let entry: Entry?
    let isSelected: Bool
    let today: DayKey
    let words: DayWords
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        let size = max(1, scale)
        Button(action: action) {
            VStack(spacing: 0) {
                Text(words.shortWeekday(day))
                    .type(.chipDay)
                    .frame(height: 16 * size)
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
            .frame(width: 52 * size)
            .foregroundStyle(isSelected ? .white : .black)
            .background(background, in: Capsule(style: .circular))
            .overlay {
                if entry == nil, !isSelected { Capsule(style: .circular).strokeBorder(Color.line, lineWidth: 1.5) }
            }
            .contentShape(.capsule)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel("\(words.full(day, today: today)), \(entry?.mood.spokenLabel ?? "not logged")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("day-\(day.text)")
    }

    private var background: Color {
        isSelected ? .black : entry?.mood.color ?? .white
    }

    @ViewBuilder private var picture: some View {
        if let entry {
            if isSelected {
                CharacterView(mood: entry.mood, color: entry.mood.color)
            } else {
                FaceView(mood: entry.mood)
            }
        } else {
            Circle()
                .strokeBorder(isSelected ? .white : Color.line, lineWidth: 2)
                .frame(width: 20, height: 20)
        }
    }
}
