import XCTest
@testable import MyMoods

@MainActor
final class DiaryTests: XCTestCase {
    private let today = DayKey("2026-12-21")!
    private let older = DayKey("2026-12-03")!

    private func makeDiary(_ store: any EntryStore, unsaved: UnsavedDraft? = nil) throws -> Diary {
        let today = today
        return try Diary(store: store, unsaved: unsaved) { today }
    }

    private func temporaryFolder() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        return folder
    }

    func testOneEntryPerDay() throws {
        let store = try DiskEntryStore(url: nil)
        let diary = try makeDiary(store)
        diary.pick(.heavyDay)
        XCTAssertTrue(diary.save())
        diary.edit()
        diary.pick(.wonderfulDay)
        diary.write("Better after lunch")
        XCTAssertTrue(diary.save())
        XCTAssertEqual(try store.load(), [today: Entry(mood: .wonderfulDay, note: "Better after lunch")])
        XCTAssertEqual(diary.entries, try store.load())
    }

    func testEntriesSurviveReopeningTheStoreOnDisk() throws {
        let url = try temporaryFolder().appending(path: "New folder/Test.store")
        try DiskEntryStore(url: url).save(Entry(mood: .calmAndSteady, note: "Tea"), on: older)
        XCTAssertEqual(try DiskEntryStore(url: url).load(), [older: Entry(mood: .calmAndSteady, note: "Tea")])
    }

    func testAStoreThatCannotBeOpenedThrowsAndIsLeftAlone() throws {
        let url = try temporaryFolder().appending(path: "Broken.store")
        let bytes = Data("this is not a database, but it may be somebody's data".utf8)
        try bytes.write(to: url)
        XCTAssertThrowsError(try DiskEntryStore(url: url).load())
        XCTAssertEqual(try Data(contentsOf: url), bytes)
    }

    func testANameIsKeptAfterARelaunchAndLeavesTheEntryAlone() throws {
        let store = try DiskEntryStore(url: nil)
        let entry = Entry(mood: .calmAndSteady, note: "Tea")
        try store.save(entry, on: today)
        let file = MoodNamesFile(url: try temporaryFolder().appending(path: "names.json"))
        let today = today
        let diary = try Diary(store: store, namesFile: file) { today }
        diary.rename(.calmAndSteady, to: "Slow and cozy")
        XCTAssertEqual(diary.entry, entry)

        let reopened = try Diary(store: store, namesFile: file) { today }
        XCTAssertEqual(reopened.names[.calmAndSteady], "Slow and cozy")
        XCTAssertEqual(reopened.entry, entry)
        reopened.rename(.calmAndSteady, to: "")
        XCTAssertEqual(file.read(), MoodNames())
    }

    func testUnreadableNamesMeanTheAppsPhrases() throws {
        let file = MoodNamesFile(url: try temporaryFolder().appending(path: "names.json"))
        XCTAssertNil(file.read())
        for text in ["not json", "[]", #"{"6":1}"#] {
            try Data(text.utf8).write(to: file.url)
            let today = today
            XCTAssertEqual(try Diary(store: DiskEntryStore(url: nil), namesFile: file) { today }.names, MoodNames(), text)
        }
    }

    func testLeavingAnEditChangesNothing() throws {
        let store = try DiskEntryStore(url: nil)
        let entry = Entry(mood: .productiveDay, note: "Finished the list")
        try store.save(entry, on: today)
        let diary = try makeDiary(store)
        diary.edit()
        XCTAssertEqual(diary.draft, Draft(mood: .productiveDay, note: "Finished the list"))
        diary.pick(.absoluteDisaster)
        diary.write("Something else")
        diary.changeCharacter()
        XCTAssertEqual(diary.entry, entry)
        diary.cancelEdit()
        XCTAssertTrue(diary.showsEntry)
        XCTAssertNil(diary.draft)
        XCTAssertEqual(diary.entry, entry)
        XCTAssertEqual(try store.load(), [today: entry])
    }

    func testChangingTheCharacterKeepsTheNote() throws {
        let diary = try makeDiary(DiskEntryStore(url: nil))
        diary.pick(.heavyDay)
        diary.write("Long day")
        diary.changeCharacter()
        XCTAssertFalse(diary.isWriting)
        diary.select(diary.selected)
        XCTAssertEqual(diary.draft?.note, "Long day", "Tapping the open day again must not drop the note")
        diary.pick(.normalDay)
        XCTAssertEqual(diary.draft, Draft(mood: .normalDay, note: "Long day"))
    }

    func testNotesAreTrimmedAndBlankNotesAreDropped() throws {
        let diary = try makeDiary(DiskEntryStore(url: nil))
        diary.pick(.normalDay)
        diary.write(" \n\t ")
        diary.save()
        XCTAssertEqual(diary.entry, Entry(mood: .normalDay, note: nil))
        diary.edit()
        diary.pick(.normalDay)
        diary.write("  Rain,\nthen sun \n")
        diary.save()
        XCTAssertEqual(diary.entry?.note, "Rain,\nthen sun")
    }

    func testALongNoteIsSavedAndLoadedWhole() throws {
        let url = try temporaryFolder().appending(path: "Long.store")
        let note = (1...100).map { "Line \($0): slow morning, long walk, then tea 🫖 with Zoë." }.joined(separator: "\n")
        XCTAssertGreaterThan(note.count, 4_900)
        let diary = try makeDiary(DiskEntryStore(url: url))
        diary.pick(.calmAndSteady)
        diary.write(note)
        XCTAssertTrue(diary.save())
        let reopened = try makeDiary(DiskEntryStore(url: url))
        XCTAssertEqual(reopened.entry, Entry(mood: .calmAndSteady, note: note))
        reopened.edit()
        XCTAssertEqual(reopened.draft?.note, note)
    }

    func testMissedDayCanBeFilledInAndFutureDaysCannotBeOpened() throws {
        let diary = try makeDiary(DiskEntryStore(url: nil))
        diary.select(today.adding(days: 1))
        XCTAssertEqual(diary.selected, today)
        diary.select(older)
        XCTAssertFalse(diary.showsEntry)
        diary.pick(.barelyGotThrough)
        diary.save()
        XCTAssertEqual(diary.entries, [older: Entry(mood: .barelyGotThrough, note: nil)])
        XCTAssertEqual(diary.selected, older)
    }

    func testMidnightMovesTodayForward() throws {
        var now = today
        let diary = try Diary(store: DiskEntryStore(url: nil)) { now }
        now = today.adding(days: 1)
        diary.refreshToday()
        XCTAssertEqual(diary.today, now)
        XCTAssertEqual(diary.selected, now)
        diary.select(older)
        now = now.adding(days: 1)
        diary.refreshToday()
        XCTAssertEqual(diary.selected, older)
    }

    func testMidnightKeepsTheNoteOnTheDayItWasStartedFor() throws {
        var now = today
        let diary = try Diary(store: DiskEntryStore(url: nil)) { now }
        diary.pick(.reallyGoodDay)
        diary.write("Still writing")
        now = today.adding(days: 1)
        diary.refreshToday()
        XCTAssertEqual(diary.draft?.note, "Still writing")
        diary.save()
        XCTAssertEqual(diary.entries, [today: Entry(mood: .reallyGoodDay, note: "Still writing")])
    }

    func testNoteInProgressSurvivesTheAppBeingClosedInTheBackground() throws {
        let folder = try temporaryFolder()
        let unsaved = UnsavedDraft(url: folder.appending(path: "draft.json"))
        let store = try DiskEntryStore(url: nil)
        let stored = Entry(mood: .heavyDay, note: "Before")
        try store.save(stored, on: today)

        let first = try makeDiary(store, unsaved: unsaved)
        first.edit()
        first.keepUnsavedWork()
        XCTAssertNil(unsaved.read(), "An untouched edit is not unsaved work")
        first.pick(.normalDay)
        first.write("After")
        first.keepUnsavedWork()

        let next = today.adding(days: 1)
        let second = try Diary(store: store, unsaved: unsaved) { next }
        XCTAssertTrue(second.isWriting)
        XCTAssertEqual(second.selected, today)
        XCTAssertEqual(second.draft, Draft(mood: .normalDay, note: "After"))
        XCTAssertEqual(second.entry, stored)
        second.changeCharacter()
        second.cancelEdit()
        XCTAssertNil(unsaved.read())
        XCTAssertEqual(try store.load(), [today: stored])
    }

    func testAFailedSaveTellsTheUserAndKeepsTheDraft() throws {
        let stored = Entry(mood: .heavyDay, note: "Before")
        let diary = try makeDiary(FailingStore(entries: [today: stored]))
        diary.edit()
        diary.pick(.normalDay)
        diary.write("After")
        XCTAssertFalse(diary.save())
        XCTAssertTrue(diary.saveFailed)
        XCTAssertTrue(diary.isWriting)
        XCTAssertEqual(diary.draft, Draft(mood: .normalDay, note: "After"))
        XCTAssertEqual(diary.entry, stored)
    }

    func testDemoEntriesMatchThePrototype() {
        XCTAssertEqual(DemoData.entries.count, 48)
        XCTAssertNil(DemoData.entries[today])
        XCTAssertNil(DemoData.entries[DayKey("2026-12-06")!])
        XCTAssertEqual(DemoData.entries[DayKey("2026-12-19")!]?.mood, .bestDayOfMyLife)
        XCTAssertEqual(DemoData.entries[DayKey("2026-11-20")!]?.mood, .absoluteDisaster)
    }
}

private struct FailingStore: EntryStore {
    struct Full: Error {}
    var entries: [DayKey: Entry]
    func load() throws -> [DayKey: Entry] { entries }
    func save(_ entry: Entry, on day: DayKey) throws { throw Full() }
}
