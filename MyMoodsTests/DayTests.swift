import XCTest
@testable import MyMoods

final class DayTests: XCTestCase {
    private func moment(_ text: String) -> Date { ISO8601DateFormatter().date(from: text)! }
    private func zone(_ name: String) -> TimeZone { TimeZone(identifier: name)! }
    private func day(_ text: String) -> DayKey { DayKey(text)! }

    func testKeyRoundTrip() {
        for text in ["2026-12-21", "2024-02-29", "2027-01-01", "0999-03-04"] {
            XCTAssertEqual(DayKey(text)?.text, text)
            XCTAssertEqual(DayKey(day(text).noonUTC, in: .gmt).text, text)
        }
    }

    func testKeyRejectsThingsThatAreNotDays() {
        for text in ["", "2026-2-3", "2026-02-30", "2025-02-29", "2026-13-01", "21-12-2026", "2026-12-21T10", "a-b-c"] {
            XCTAssertNil(DayKey(text), text)
        }
    }

    func testKeyIsTheLocalCalendarDay() {
        let instant = moment("2026-12-21T23:30:00Z")
        XCTAssertEqual(DayKey(instant, in: zone("America/Los_Angeles")).text, "2026-12-21")
        XCTAssertEqual(DayKey(instant, in: zone("Europe/Kyiv")).text, "2026-12-22")
        XCTAssertEqual(DayKey(instant, in: zone("Pacific/Kiritimati")).text, "2026-12-22")
    }

    func testStoredKeyReadsTheSameWhateverTheTimeZone() {
        let original = NSTimeZone.default
        defer { NSTimeZone.default = original }
        let words = DayWords(locale: Locale(identifier: "en_GB"))
        for name in ["Pacific/Kiritimati", "Pacific/Pago_Pago", "Asia/Kathmandu"] {
            NSTimeZone.default = zone(name)
            XCTAssertEqual(day("2026-12-21").text, "2026-12-21")
            XCTAssertEqual(day("2026-12-21").dayOfMonth, 21)
            XCTAssertEqual(words.full(day("2026-12-21"), today: day("2026-12-21")), "Monday 21 December")
        }
    }

    func testDayArithmeticCrossesClockChangesMonthsAndYears() {
        XCTAssertEqual(day("2026-03-28").adding(days: 2).text, "2026-03-30")
        XCTAssertEqual(day("2026-12-31").adding(days: 1).text, "2027-01-01")
        XCTAssertEqual(day("2024-02-28").days(until: day("2024-03-01")), 2)
        XCTAssertLessThan(day("2026-09-30"), day("2026-10-01"))
    }

    func testChipsCoverSixtyDaysAndEndToday() {
        let days = Diary.days(today: day("2026-12-21"), oldest: nil)
        XCTAssertEqual(days.count, 61)
        XCTAssertEqual(days.first?.text, "2026-10-22")
        XCTAssertEqual(days.last?.text, "2026-12-21")
        XCTAssertEqual(Diary.days(today: day("2026-12-21"), oldest: day("2026-12-01")), days)
    }

    func testChipsReachBackToAnOlderEntry() {
        let days = Diary.days(today: day("2026-12-21"), oldest: day("2025-12-21"))
        XCTAssertEqual(days.count, 366)
        XCTAssertEqual(days.first?.text, "2025-12-21")
        XCTAssertEqual(Set(days).count, days.count)
    }

    func testHeadlines() {
        let words = DayWords(locale: Locale(identifier: "en_GB"))
        let today = day("2026-12-21")
        let expected = [
            "2026-12-21": "How was today?",
            "2026-12-20": "How was yesterday?",
            "2026-12-19": "How was Saturday?",
            "2026-12-15": "How was Tuesday?",
            "2026-12-14": "How was 14\u{A0}December?",
            "2026-12-03": "How was 3\u{A0}December?",
            "2025-12-21": "How was 21\u{A0}December\u{A0}2025?",
        ]
        for (key, headline) in expected {
            XCTAssertEqual(words.headline(for: day(key), today: today), headline)
        }
        XCTAssertEqual(words.noteQuestion(for: day("2026-12-20"), today: today), "Anything to remember about yesterday?")
        XCTAssertEqual(words.noteQuestion(for: day("2026-12-03"), today: today), "Anything to remember about 3 December?")
    }

    func testDatesFollowTheUsersFormat() {
        let words = DayWords(locale: Locale(identifier: "en_US"))
        XCTAssertEqual(words.headline(for: day("2026-12-03"), today: day("2026-12-21")), "How was December\u{A0}3?")
        XCTAssertEqual(words.full(day("2026-12-21"), today: day("2026-12-21")), "Monday, December 21")
        XCTAssertEqual(words.shortWeekday(day("2026-12-21")), "Mon")
    }
}
