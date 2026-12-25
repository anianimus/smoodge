import XCTest
@testable import MyMoods

final class CalendarTests: XCTestCase {
    func testADayIsTheLocalCalendarDay() {
        let instant = ISO8601DateFormatter().date(from: "2026-12-21T23:30:00Z")!
        XCTAssertEqual(DayKey(instant, in: TimeZone(identifier: "America/Los_Angeles")!).text, "2026-12-21")
        XCTAssertEqual(DayKey(instant, in: TimeZone(identifier: "Europe/Kyiv")!).text, "2026-12-22")
    }

    func testAMonthStartsUnderItsWeekday() {
        let december = Month(of: DayKey("2026-12-21")!)
        let mondayFirst = december.weeks(firstWeekday: 2).map { $0.map { $0?.dayOfMonth } }
        XCTAssertEqual(mondayFirst.count, 5)
        XCTAssertEqual(mondayFirst.first, [nil, 1, 2, 3, 4, 5, 6])
        XCTAssertEqual(mondayFirst.last, [28, 29, 30, 31, nil, nil, nil])
        XCTAssertEqual(december.weeks(firstWeekday: 1).first?.map { $0?.dayOfMonth }, [nil, nil, 1, 2, 3, 4, 5])
    }
}
