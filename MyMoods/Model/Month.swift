import Foundation

/// A calendar month, known by its first day.
struct Month: Hashable, Sendable {
    let first: DayKey

    init(of day: DayKey) {
        first = day.adding(days: 1 - day.dayOfMonth)
    }

    private var next: Month { Month(of: first.adding(days: 31)) }

    /// Every month from the one of `oldest` to the one of `today`.
    static func months(from oldest: DayKey, through today: DayKey) -> [Month] {
        var months = [Month(of: oldest)]
        while let last = months.last, last.next.first <= today { months.append(last.next) }
        return months
    }

    /// The days in rows of seven, with nil before the first day and after the last one.
    /// `firstWeekday` counts as in `Calendar`: 1 is Sunday, 2 is Monday.
    func weeks(firstWeekday: Int) -> [[DayKey?]] {
        let blanks = (DayKey.utc.component(.weekday, from: first.noonUTC) - firstWeekday + 7) % 7
        let length = first.days(until: next.first)
        return stride(from: -blanks, to: length, by: 7).map { start in
            (start..<start + 7).map { (0..<length).contains($0) ? first.adding(days: $0) : nil }
        }
    }
}
