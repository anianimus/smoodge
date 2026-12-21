import Foundation

/// A calendar day with no time and no time zone, stored as "yyyy-MM-dd".
/// An entry keeps its day even when the user travels.
struct DayKey: Hashable, Comparable, Codable, Sendable {
    let text: String

    /// The day it is at `moment` for someone in `timeZone`.
    init(_ moment: Date, in timeZone: TimeZone) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        self.init(moment, calendar: calendar)
    }

    /// Reads "yyyy-MM-dd". Returns nil for anything that is not a real day.
    init?(_ text: String) {
        let parts = text.split(separator: "-", omittingEmptySubsequences: false).compactMap { Int($0) }
        guard parts.count == 3,
              let noon = Self.utc.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
        else { return nil }
        self.init(noon, calendar: Self.utc)
        guard self.text == text else { return nil }
    }

    private init(_ moment: Date, calendar: Calendar) {
        let parts = calendar.dateComponents([.year, .month, .day], from: moment)
        text = String(format: "%04d-%02d-%02d", locale: Locale(identifier: "en_US_POSIX"),
                      parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = .gmt
        return calendar
    }()

    /// Noon of this day in UTC, for arithmetic and for display with a UTC style.
    var noonUTC: Date {
        let parts = text.split(separator: "-").compactMap { Int($0) }
        return Self.utc.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12)) ?? .distantPast
    }

    var year: Int { Self.utc.component(.year, from: noonUTC) }
    var month: Int { Self.utc.component(.month, from: noonUTC) }
    var dayOfMonth: Int { Self.utc.component(.day, from: noonUTC) }

    func adding(days: Int) -> DayKey {
        DayKey(Self.utc.date(byAdding: .day, value: days, to: noonUTC) ?? noonUTC, calendar: Self.utc)
    }

    func days(until other: DayKey) -> Int {
        Self.utc.dateComponents([.day], from: noonUTC, to: other.noonUTC).day ?? 0
    }

    static func < (a: DayKey, b: DayKey) -> Bool { a.text < b.text }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        guard let key = DayKey(try container.decode(String.self)) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Not a yyyy-MM-dd day")
        }
        self = key
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(text)
    }
}
