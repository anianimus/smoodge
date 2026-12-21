import UserNotifications
import XCTest
@testable import MyMoods

@MainActor
final class ReminderTests: XCTestCase {
    private let today = DayKey("2026-12-21")!
    /// Minutes since midnight. Noon, unless a test changes it.
    private var minute = 12 * 60

    private func makeDiary(_ entries: [DayKey] = []) throws -> Diary {
        let store = try DiskEntryStore(url: nil)
        for day in entries { try store.save(Entry(mood: .normalDay, note: nil), on: day) }
        let today = today
        return try Diary(store: store) { today }
    }

    private func makeReminder(_ center: any ReminderCenter, _ diary: Diary, file: ReminderFile? = nil) -> Reminder {
        Reminder(center: center, file: file, currentDay: { diary.today }, currentMinute: { self.minute },
                 isSaved: { diary.entries[$0] != nil })
    }

    private func temporaryFile() -> ReminderFile {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString)-reminder.json")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        return ReminderFile(url: url)
    }

    func testItIsOffAtNineInTheEveningAtFirst() async throws {
        let center = FakeReminderCenter(.allowed)
        let reminder = makeReminder(center, try makeDiary())
        await reminder.refresh().value
        XCTAssertFalse(reminder.isOn)
        XCTAssertEqual(reminder.choice, ReminderChoice(isWanted: false, hour: 21, minute: 0))
        XCTAssertEqual(center.pending, [])
        XCTAssertEqual(center.timesAsked, 0)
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

    func testSavedDaysAreLeftOut() async throws {
        let center = FakeReminderCenter(.allowed)
        // A day can already be saved ahead of today after travelling west.
        let reminder = makeReminder(center, try makeDiary([today, today.adding(days: 1)]))
        await reminder.save(hour: 21, minute: 0)
        XCTAssertEqual(center.pending.count, 28)
        XCTAssertEqual(center.pending.first?.day, today.adding(days: 2))
        XCTAssertEqual(center.timesAsked, 0)
    }

    func testTodayIsLeftOutOnceTheTimeHasPassed() async throws {
        let center = FakeReminderCenter(.allowed)
        let reminder = makeReminder(center, try makeDiary())
        minute = 21 * 60 - 1
        await reminder.save(hour: 21, minute: 0)
        XCTAssertEqual(center.pending.first?.day, today)
        minute = 21 * 60
        await reminder.refresh().value
        XCTAssertEqual(center.pending.first?.day, today.adding(days: 1))
        XCTAssertEqual(center.pending.count, 29)
        await reminder.save(hour: 22, minute: 30)
        XCTAssertEqual(center.pending.first, DayReminder(day: today, hour: 22, minute: 30))
    }

    func testTheNextReminderIsTodayUntilItsTimeOrUntilTheDayIsSaved() async throws {
        let diary = try makeDiary()
        let reminder = makeReminder(FakeReminderCenter(.allowed), diary)
        XCTAssertNil(reminder.daysUntilNext, "It is off")
        await reminder.save(hour: 21, minute: 0)
        XCTAssertEqual(reminder.daysUntilNext, 0)
        minute = 21 * 60
        XCTAssertEqual(reminder.daysUntilNext, 1)
        minute = 12 * 60
        diary.pick(.calmAndSteady)
        XCTAssertTrue(diary.save())
        XCTAssertEqual(reminder.daysUntilNext, 1)
        reminder.turnOff()
        XCTAssertNil(reminder.daysUntilNext)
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

    func testRevokedPermissionTurnsItOff() async throws {
        let center = FakeReminderCenter(.allowed)
        let reminder = makeReminder(center, try makeDiary())
        await reminder.save(hour: 21, minute: 0)
        center.status = .refused
        await reminder.refresh().value
        XCTAssertFalse(reminder.isOn)
        XCTAssertEqual(reminder.permission, .refused)
        XCTAssertEqual(center.pending, [])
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

    func testAnUnreadableFileMeansDefaults() throws {
        for text in ["not json", "{}", #"{"isWanted":true,"hour":24,"minute":0}"#, #"{"isWanted":true,"hour":9,"minute":-5}"#] {
            let file = temporaryFile()
            try Data(text.utf8).write(to: file.url)
            XCTAssertNil(file.read(), text)
            XCTAssertEqual(makeReminder(FakeReminderCenter(.allowed), try makeDiary(), file: file).choice, ReminderChoice())
        }
    }

    func testOverlappingRefreshesEndWithTheLastState() async throws {
        let center = SlowCenter()
        let diary = try makeDiary()
        let reminder = makeReminder(center, diary)
        reminder.want()
        let first = reminder.refresh()
        await center.waitUntilPlanning()
        // The first run is now stuck halfway with the old time.
        let early = Task { await reminder.save(hour: 8, minute: 15) }
        let late = Task { await reminder.save(hour: 22, minute: 45) }
        while reminder.choice.hour != 22 { await Task.yield() }
        diary.pick(.heavyDay)
        diary.save()
        let last = reminder.clearDeliveredAndRefresh()
        center.release()
        await first.value
        await last.value
        await early.value
        await late.value
        XCTAssertEqual(center.mostAtOnce, 1)
        XCTAssertEqual(center.pending.count, 29)
        XCTAssertEqual(center.pending.first, DayReminder(day: today.adding(days: 1), hour: 22, minute: 45))
        XCTAssertEqual(center.runs, 2, "Calls during a run become one more run")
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

    func testATappedReminderKeepsWhatIsBeingWritten() throws {
        let older = today.adding(days: -4)
        let diary = try makeDiary([older])
        diary.select(older)
        diary.edit()
        diary.openReminded(today)
        XCTAssertEqual(diary.selected, older)
        XCTAssertTrue(diary.isEditing)
        diary.pick(.heavyDay)
        diary.write("Half a sentence")
        diary.openReminded(today)
        XCTAssertEqual(diary.selected, older)
        XCTAssertTrue(diary.isWriting)
        XCTAssertEqual(diary.draft, Draft(mood: .heavyDay, note: "Half a sentence"))
    }

    func testOnlyRemindersHaveADay() {
        XCTAssertEqual(DayReminder.day(in: "reminder-2026-12-21"), today)
        for text in ["2026-12-21", "reminder-", "reminder-2026-13-01", "other-2026-12-21"] {
            XCTAssertNil(DayReminder.day(in: text), text)
        }
    }

    func testTheNotificationHasAFixedTextAndALocalTime() throws {
        let request = SystemReminderCenter.request(for: DayReminder(day: today, hour: 21, minute: 5))
        XCTAssertEqual(request.identifier, "reminder-2026-12-21")
        XCTAssertEqual(request.content.title, "How was today?")
        XCTAssertEqual(request.content.body, "Choose the character that fits your day.")
        XCTAssertNotNil(request.content.sound)
        XCTAssertNil(request.content.badge)
        let trigger = try XCTUnwrap(request.trigger as? UNCalendarNotificationTrigger)
        XCTAssertFalse(trigger.repeats)
        let moment = trigger.dateComponents
        XCTAssertEqual([moment.year, moment.month, moment.day, moment.hour, moment.minute], [2026, 12, 21, 21, 5])
        XCTAssertEqual(moment.calendar?.identifier, .gregorian)
        XCTAssertNil(moment.timeZone)
        XCTAssertEqual(moment.calendar?.timeZone, .autoupdatingCurrent)
    }
}

/// Holds the first plan until `release()`.
@MainActor
private final class SlowCenter: ReminderCenter {
    private(set) var pending: [DayReminder] = []
    private(set) var runs = 0
    private(set) var mostAtOnce = 0
    private var active = 0
    private var held: CheckedContinuation<Void, Never>?

    func permission() async -> ReminderPermission { .allowed }
    func ask() async -> ReminderPermission { .allowed }
    func clearDelivered() async {}

    func replacePending(with reminders: [DayReminder]) async {
        runs += 1
        active += 1
        mostAtOnce = max(mostAtOnce, active)
        if runs == 1 { await withCheckedContinuation { held = $0 } }
        pending = reminders
        active -= 1
    }

    func waitUntilPlanning() async {
        while held == nil { await Task.yield() }
    }

    func release() {
        held?.resume()
        held = nil
    }
}
