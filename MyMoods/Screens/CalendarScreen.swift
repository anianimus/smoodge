import SwiftUI

/// A month of days in the colors of their moods. Swipe or use the buttons for another month.
struct CalendarScreen: View {
    let diary: Diary
    let screen: ScreenSize
    /// Hidden while its capsule grows into the card.
    let flyingDay: DayKey?
    /// Gets the day and where its chip is on the screen.
    let onSelect: (DayKey, CGRect) -> Void
    let onClose: () -> Void

    /// The month on screen, kept up to date by the scroll view.
    @State private var month: Month?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let words = DayWords()

    init(diary: Diary, screen: ScreenSize, flyingDay: DayKey?, onSelect: @escaping (DayKey, CGRect) -> Void,
         onClose: @escaping () -> Void) {
        self.diary = diary
        self.screen = screen
        self.flyingDay = flyingDay
        self.onSelect = onSelect
        self.onClose = onClose
        _month = State(initialValue: Month(of: diary.selected))
    }

    var body: some View {
        let days = diary.days
        let months = Month.months(from: days.first ?? diary.today, through: diary.today)
        let index = months.firstIndex { $0 == month } ?? 0
        ScrollView {
            VStack(spacing: 0) {
                header(words.title(of: months[index]))
                MonthPages(diary: diary, months: months, oldest: days.first ?? diary.today, width: screen.width,
                           words: words, flyingDay: flyingDay, month: $month, onSelect: onSelect)
                    // Seven columns leave no room for more, so the text stops growing where the day row's does.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.top, 28)
                Spacer(minLength: 16)
                HStack {
                    turnButton("Previous month", to: index - 1, in: months) { Chevron() }
                        .accessibilityIdentifier("previous-month")
                    Spacer()
                    turnButton("Next month", to: index + 1, in: months) { Chevron().scaleEffect(x: -1) }
                        .accessibilityIdentifier("next-month")
                }
                .padding(.horizontal, 20)
            }
            .padding(.top, screen.contentTop)
            .padding(.bottom, max(screen.bottom, 12) + 8)
            .frame(minHeight: screen.height, alignment: .top)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .accessibilityAction(.escape, onClose)
    }

    private func header(_ title: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            TitleText(title, .big)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("calendar-title")
                .frame(maxWidth: .infinity, alignment: .leading)
            RoundButton(label: "Close calendar", action: onClose) { Cross() }
                .accessibilityIdentifier("close-calendar")
                // Centered on the title's first line without making it taller.
                .padding(.vertical, -4)
        }
        .padding(.horizontal, 20)
    }

    private func turnButton(_ label: String, to index: Int, in months: [Month],
                            @ViewBuilder icon: () -> some View) -> some View {
        let isOff = !months.indices.contains(index)
        return RoundButton(label: label) {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { month = months[index] }
            AccessibilityNotification.Announcement(words.title(of: months[index])).post()
        } icon: {
            icon()
        }
        .disabled(isOff)
        .opacity(isOff ? 0.3 : 1)
    }
}

/// The weekdays and the months under them, one page each and all as tall as six weeks.
private struct MonthPages: View {
    let diary: Diary
    let months: [Month]
    let oldest: DayKey
    let width: CGFloat
    let words: DayWords
    let flyingDay: DayKey?
    @Binding var month: Month?
    let onSelect: (DayKey, CGRect) -> Void

    @Environment(\.calendar) private var calendar
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    private static let gap: CGFloat = 5
    private static let rowGap: CGFloat = 6
    private var column: CGFloat { (width - 40 - 6 * Self.gap) / 7 }
    private var row: CGFloat { DayChip.height(scale: scale) }

    var body: some View {
        VStack(spacing: 10) {
            weekdays
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: 0) {
                    ForEach(months, id: \.self) { month in
                        page(month).frame(width: width)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $month)
            .scrollIndicators(.hidden)
            .frame(height: 6 * row + 5 * Self.rowGap)
        }
    }

    /// Hidden from VoiceOver, because every day says its weekday.
    private var weekdays: some View {
        HStack(spacing: Self.gap) {
            // The second week of a month is always a whole one.
            ForEach(months[0].weeks(firstWeekday: calendar.firstWeekday)[1], id: \.self) { day in
                Text(day.map(words.narrowWeekday) ?? "")
                    .type(.chipDay)
                    .foregroundStyle(Color.soft)
                    .frame(width: column)
            }
        }
        .accessibilityHidden(true)
    }

    private func page(_ month: Month) -> some View {
        VStack(spacing: Self.rowGap) {
            ForEach(month.weeks(firstWeekday: calendar.firstWeekday), id: \.self) { week in
                HStack(spacing: Self.gap) {
                    ForEach(week.indices, id: \.self) { index in
                        cell(week[index]).frame(width: column, height: row, alignment: .top)
                    }
                }
            }
        }
    }

    @ViewBuilder private func cell(_ day: DayKey?) -> some View {
        if let day, day >= oldest, day <= diary.today {
            GeometryReader { geometry in
                DayChip(day: day, entry: diary.entries[day], isBlack: day == diary.today, today: diary.today,
                        words: words, column: column) { onSelect(day, geometry.frame(in: .global)) }
                    .accessibilityIdentifier("calendar-day-\(day.text)")
            }
            .opacity(day == flyingDay ? 0 : 1)
        } else if let day {
            Text(day.dayOfMonth, format: .number.grouping(.never))
                .type(.chipNumber)
                .foregroundStyle(Color.line)
                .frame(height: 20 * max(1, scale))
                .padding(.top, 8)
                .accessibilityHidden(true)
        } else {
            Color.clear
        }
    }
}
