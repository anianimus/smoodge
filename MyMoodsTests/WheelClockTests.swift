import XCTest
@testable import MyMoods

final class WheelClockTests: XCTestCase {
    func testATwentyFourHourClock() {
        let clock = WheelClock(locale: Locale(identifier: "en_GB"))
        XCTAssertFalse(clock.hasPeriods)
        XCTAssertEqual(clock.hours.count, 24)
        XCTAssertEqual([clock.hours[0], clock.hours[9], clock.hours[23]], ["00", "09", "23"])
        XCTAssertEqual(clock.minutes, ["00", "05", "10", "15", "20", "25", "30", "35", "40", "45", "50", "55"])
        XCTAssertEqual(clock.periods, [])
        XCTAssertEqual(clock.text(hour: 21, minute: 0), "21:00")
        XCTAssertEqual(clock.text(hour: 7, minute: 5), "07:05")
        for hour in 0..<24 { XCTAssertEqual(clock.hour(atRow: clock.row(ofHour: hour), current: 3), hour) }
    }

    func testATwelveHourClock() {
        let clock = WheelClock(locale: Locale(identifier: "en_US"))
        XCTAssertTrue(clock.hasPeriods)
        XCTAssertEqual(clock.hours, ["12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"])
        XCTAssertEqual(clock.periods, ["AM", "PM"])
        // The space before PM is a narrow one.
        XCTAssertEqual(clock.text(hour: 21, minute: 0).replacing("\u{202F}", with: " "), "9:00 PM")
        XCTAssertEqual(clock.text(hour: 0, minute: 5).replacing("\u{202F}", with: " "), "12:05 AM")
        for hour in 0..<24 { XCTAssertEqual(clock.hour(atRow: clock.row(ofHour: hour), current: hour), hour) }
        XCTAssertEqual(clock.hour(atRow: 0, current: 21), 12, "12 in the evening half is noon")
        XCTAssertEqual(clock.hour(21, inPeriod: 0), 9)
        XCTAssertEqual(clock.hour(9, inPeriod: 1), 21)
        XCTAssertEqual(clock.hour(12, inPeriod: 0), 0)
    }
}
