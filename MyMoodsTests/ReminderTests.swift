import XCTest
@testable import MyMoods

@MainActor
final class ReminderTests: XCTestCase {
    private let today = DayKey("2026-12-21")!

    private func makeDiary() throws -> Diary {
        let today = today
        return try Diary(store: DiskEntryStore(url: nil)) { today }
    }

    /// It is always noon.
    private func makeReminder(_ center: FakeReminderCenter, _ diary: Diary, file: ReminderFile? = nil) -> Reminder {
        Reminder(center: center, file: file, currentDay: { diary.today }, currentMinute: { 12 * 60 },
                 isSaved: { diary.entries[$0] != nil })
    }

    private func temporaryFile() -> ReminderFile {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString)-reminder.json")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return ReminderFile(url: url)
    }

    func testThirtyDaysArePlannedStartingToday() async throws {
        let center = FakeReminderCenter(.unasked)
        let reminder = makeReminder(center, try makeDiary())
        await reminder.save(hour: 21, minute: 0)
        XCTAssertTrue(reminder.isOn)
        XCTAssertEqual(center.timesAsked, 1)
        XCTAssertEqual(center.pending.count, 30)
        XCTAssertEqual(center.pending.first, DayReminder(day: today, hour: 21, minute: 0))
        XCTAssertEqual(center.pending.last?.identifier, "reminder-2027-01-19")
    }

    func testSavingADayCancelsItsReminder() async throws {
        let center = FakeReminderCenter(.allowed)
        let diary = try makeDiary()
        let reminder = makeReminder(center, diary)
        await reminder.save(hour: 21, minute: 0)
        XCTAssertEqual(center.pending.first?.day, today)
        diary.pick(.calmAndSteady)
        XCTAssertTrue(diary.save())
        await reminder.clearDeliveredAndRefresh().value
        XCTAssertEqual(center.pending.first?.day, today.adding(days: 1))
        XCTAssertEqual(center.timesCleared, 1)
    }

    func testTurningOffClearsEverything() async throws {
        let center = FakeReminderCenter(.allowed)
        let file = temporaryFile()
        let reminder = makeReminder(center, try makeDiary(), file: file)
        await reminder.save(hour: 21, minute: 0)
        reminder.turnOff()
        XCTAssertFalse(reminder.isOn)
        await reminder.refresh().value
        XCTAssertEqual(center.pending, [])
        XCTAssertEqual(file.read()?.isWanted, false)
    }

    func testRefusedThenAllowedInSettingsTurnsOnByItself() async throws {
        let center = FakeReminderCenter(.unasked)
        center.answer = .refused
        let file = temporaryFile()
        let reminder = makeReminder(center, try makeDiary(), file: file)
        await reminder.save(hour: 21, minute: 0)
        XCTAssertFalse(reminder.isOn)
        XCTAssertEqual(reminder.permission, .refused)
        XCTAssertEqual(center.pending, [])
        XCTAssertEqual(file.read()?.isWanted, true)

        center.status = .allowed
        await reminder.clearDeliveredAndRefresh().value
        XCTAssertTrue(reminder.isOn)
        XCTAssertEqual(center.pending.count, 30)
    }

    func testTheChoiceSurvivesARelaunch() async throws {
        let file = temporaryFile()
        let first = makeReminder(FakeReminderCenter(.allowed), try makeDiary(), file: file)
        await first.save(hour: 7, minute: 35)

        let center = FakeReminderCenter(.allowed)
        let second = makeReminder(center, try makeDiary(), file: file)
        await second.refresh().value
        XCTAssertTrue(second.isOn)
        XCTAssertEqual(second.choice, ReminderChoice(isWanted: true, hour: 7, minute: 35))
        XCTAssertEqual(center.pending.first, DayReminder(day: today.adding(days: 1), hour: 7, minute: 35))
    }

    func testATappedReminderOpensItsDay() throws {
        var now = today
        let diary = try Diary(store: DiskEntryStore(url: nil)) { now }
        now = today.adding(days: 1)
        diary.openReminded(try XCTUnwrap(DayReminder.day(in: "reminder-2026-12-21")))
        XCTAssertEqual(diary.today, now)
        XCTAssertEqual(diary.selected, today, "Last night's reminder opens yesterday")
        diary.openReminded(now)
        XCTAssertEqual(diary.selected, now)
    }
}
