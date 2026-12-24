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
                        DayChip(day: day, entry: diary.entries[day], isBlack: day == diary.selected,
                                today: diary.today, words: words, names: diary.names) { onSelect(day) }
                            .accessibilityAddTraits(day == diary.selected ? .isSelected : [])
                            .accessibilityIdentifier("day-\(day.text)")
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
