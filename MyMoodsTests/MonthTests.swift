import XCTest
@testable import MyMoods

final class MonthTests: XCTestCase {
    private func day(_ text: String) -> DayKey { DayKey(text)! }
    private func weeks(_ month: String, firstWeekday: Int) -> [[Int?]] {
        Month(of: day("\(month)-15")).weeks(firstWeekday: firstWeekday).map { $0.map { $0?.dayOfMonth } }
    }

    func testAMonthStartsUnderItsWeekday() {
        let mondayFirst = weeks("2026-12", firstWeekday: 2)
        XCTAssertEqual(mondayFirst.count, 5)
        XCTAssertEqual(mondayFirst.first, [nil, 1, 2, 3, 4, 5, 6])
        XCTAssertEqual(mondayFirst.last, [28, 29, 30, 31, nil, nil, nil])

        let sundayFirst = weeks("2026-12", firstWeekday: 1)
        XCTAssertEqual(sundayFirst.first, [nil, nil, 1, 2, 3, 4, 5])
        XCTAssertEqual(sundayFirst.last, [27, 28, 29, 30, 31, nil, nil])
    }

    func testNovember2026TakesSixRowsFromMonday() {
        let mondayFirst = weeks("2026-11", firstWeekday: 2)
        XCTAssertEqual(mondayFirst.count, 6)
        XCTAssertEqual(mondayFirst.first, [nil, nil, nil, nil, nil, nil, 1])
        XCTAssertEqual(mondayFirst.last, [30, nil, nil, nil, nil, nil, nil])
        XCTAssertEqual(weeks("2026-11", firstWeekday: 1).count, 5)
    }

    func testEveryMonthHasAllItsDaysAndAWholeSecondWeek() {
        for month in Month.months(from: day("2023-12-31"), through: day("2025-03-01")) {
            for firstWeekday in 1...7 {
                let weeks = month.weeks(firstWeekday: firstWeekday)
                let days = weeks.joined().compactMap { $0 }
                XCTAssertEqual(days.first, month.first)
                XCTAssertEqual(Month(of: days.last!), month)
                XCTAssertNotEqual(Month(of: days.last!.adding(days: 1)), month)
                XCTAssertTrue(weeks.allSatisfy { $0.count == 7 })
                XCTAssertFalse(weeks[1].contains(nil))
            }
        }
    }

    func testMonthsRunFromTheOldestDayToTodayAcrossAYear() {
        func firsts(_ oldest: String, _ today: String) -> [String] {
            Month.months(from: day(oldest), through: day(today)).map(\.first.text)
        }
        XCTAssertEqual(firsts("2026-11-30", "2027-02-01"), ["2026-11-01", "2026-12-01", "2027-01-01", "2027-02-01"])
        XCTAssertEqual(firsts("2026-12-01", "2026-12-31"), ["2026-12-01"])
    }

    func testTitlesAndWeekdaysFollowTheUsersLanguage() {
        let december = Month(of: day("2026-12-21"))
        XCTAssertEqual(DayWords(locale: Locale(identifier: "en_GB")).title(of: december), "December 2026")
        XCTAssertEqual(DayWords(locale: Locale(identifier: "de_DE")).title(of: december), "Dezember 2026")
        XCTAssertEqual(DayWords(locale: Locale(identifier: "de_DE")).narrowWeekday(day("2026-12-22")), "D")
    }
}
