import Foundation

/// The values of the time wheel in the user's clock: 00 to 23, or 1 to 12 with AM and PM.
struct WheelClock {
    static let minuteStep = 5

    let hasPeriods: Bool
    let hours: [String]
    let minutes: [String]
    /// AM and PM, or nothing on a 24-hour clock.
    let periods: [String]
    private let locale: Locale

    init(locale: Locale = .autoupdatingCurrent) {
        func digits(_ value: Int, _ length: Int) -> String {
            value.formatted(.number.precision(.integerLength(length...)).grouping(.never).locale(locale))
        }
        self.locale = locale
        hasPeriods = [.oneToTwelve, .zeroToEleven].contains(locale.hourCycle)
        hours = hasPeriods ? (0..<12).map { digits($0 == 0 ? 12 : $0, 1) } : (0..<24).map { digits($0, 2) }
        minutes = stride(from: 0, to: 60, by: Self.minuteStep).map { digits($0, 2) }
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        periods = hasPeriods ? [calendar.amSymbol, calendar.pmSymbol] : []
    }

    /// The row of an hour from 0 to 23.
    func row(ofHour hour: Int) -> Int { hasPeriods ? hour % 12 : hour }

    /// The hour from 0 to 23 for a row, with the period of `current`.
    func hour(atRow row: Int, current: Int) -> Int { hasPeriods ? row + current / 12 * 12 : row }

    /// The same hour in the other half of the day. Period 0 is AM.
    func hour(_ hour: Int, inPeriod period: Int) -> Int { hour % 12 + period * 12 }

    /// "21:00" and "07:05", or "9:00 PM"
    func text(hour: Int, minute: Int) -> String {
        let moment = DayKey.utc.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: hour, minute: minute)) ?? .distantPast
        let style = Date.FormatStyle(locale: locale, calendar: DayKey.utc, timeZone: .gmt)
        return moment.formatted(style.hour(hasPeriods ? .defaultDigits(amPM: .abbreviated) : .twoDigits(amPM: .omitted))
            .minute(.twoDigits))
    }
}
