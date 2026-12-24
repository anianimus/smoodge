import Foundation

/// Turns days into the words the screens show, in the user's date format.
struct DayWords {
    var locale: Locale = .autoupdatingCurrent

    /// "today", "yesterday", "Thursday", or "3 December" for anything older than six days.
    func name(of day: DayKey, today: DayKey) -> String {
        switch day.days(until: today) {
        case 0: "today"
        case 1: "yesterday"
        case 2...6: format(day) { $0.weekday(.wide) }
        default: dayMonth(day, today: today)
        }
    }

    /// No-break spaces keep a date on one line.
    func headline(for day: DayKey, today: DayKey) -> String {
        "How was \(name(of: day, today: today).replacing(" ", with: "\u{A0}"))?"
    }

    func noteQuestion(for day: DayKey, today: DayKey) -> String {
        "Anything to remember about \(name(of: day, today: today))?"
    }

    /// "Monday, 21 December", with the year once it is not this year.
    func full(_ day: DayKey, today: DayKey) -> String {
        format(day) {
            let style = $0.weekday(.wide).day().month(.wide)
            return day.year == today.year ? style : style.year()
        }
    }

    /// "Monday, 21 December 2026", for text that is read in any year.
    func withYear(_ day: DayKey) -> String {
        format(day) { $0.weekday(.wide).day().month(.wide).year() }
    }

    func shortWeekday(_ day: DayKey) -> String {
        format(day) { $0.weekday(.abbreviated) }
    }

    func narrowWeekday(_ day: DayKey) -> String {
        format(day) { $0.weekday(.narrow) }
    }

    /// "December 2026"
    func title(of month: Month) -> String {
        format(month.first) { $0.month(.wide).year() }
    }

    private func dayMonth(_ day: DayKey, today: DayKey) -> String {
        format(day) {
            let style = $0.day().month(.wide)
            return day.year == today.year ? style : style.year()
        }
    }

    private func format(_ day: DayKey, _ fields: (Date.FormatStyle) -> Date.FormatStyle) -> String {
        day.noonUTC.formatted(fields(Date.FormatStyle(locale: locale, calendar: DayKey.utc, timeZone: .gmt)))
    }
}
