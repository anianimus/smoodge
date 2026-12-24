import XCTest

@MainActor
final class MyMoodsUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        // A new store on disk for every test, so a relaunch reads real saved data.
        app.launchArguments = ["--today", "2026-12-21", "--store", "UITest-\(UUID().uuidString)"]
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func tap(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        XCTAssertTrue(target.waitForExistence(timeout: 5), "\(identifier) is missing", file: file, line: line)
        let hittable = expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: target)
        wait(for: [hittable], timeout: 5)
        target.tap()
    }

    private func expect(_ identifier: String, says text: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        XCTAssertTrue(target.waitForExistence(timeout: 5), "\(identifier) is missing", file: file, line: line)
        let matches = expectation(for: NSPredicate(format: "label == %@", text), evaluatedWith: target)
        wait(for: [matches], timeout: 5)
    }

    /// Taps a character's color on the bar, unless that one is shown, then chooses it.
    private func choose(_ score: Int, file: StaticString = #filePath, line: UInt = #line) {
        let picker = element("mood-picker")
        XCTAssertTrue(picker.waitForExistence(timeout: 5), "The picker is missing", file: file, line: line)
        // "Just a normal day, 5 out of 10"
        let words = (picker.value as? String ?? "").split(separator: " ")
        guard let shown = words.dropLast(3).last.flatMap({ Int($0) }) else {
            return XCTFail("The picker shows no character", file: file, line: line)
        }
        if score != shown { tapColor(score, shown: shown, of: picker, margin: 20) }
        tap("choose", file: file, line: line)
    }

    /// Taps a color on the bar at the end of an element.
    private func tapColor(_ score: Int, shown: Int, of target: XCUIElement, margin: CGFloat) {
        // The bar has gaps of 4 and one wide color of 68. Its middle is 52 above the element's end.
        let narrow = (target.frame.width - 2 * margin - 68 - 40) / 10
        let x = margin + CGFloat(score) * (narrow + 4) + narrow / 2 + (score > shown ? 68 - narrow : 0)
        target.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: target.frame.height - 52)).tap()
        let matches = expectation(for: NSPredicate(format: "value ENDSWITH %@", ", \(score) out of 10"), evaluatedWith: target)
        wait(for: [matches], timeout: 5)
    }

    private func scroll(to identifier: String) {
        for _ in 0..<5 where !element(identifier).isHittable { app.swipeUp() }
    }

    private func typeNote(_ text: String) {
        tap("note")
        element("note").typeText(text)
    }

    func testLogTodayWithNoteAndSeeItAfterRelaunch() {
        app.launch()
        expect("headline", says: "How was today?")
        choose(8)
        expect("note-phrase", says: "Really good day")
        typeNote("Fixed the kitchen light")
        XCTAssertTrue(element("save-day").isHittable, "The keyboard hides Save day")
        XCTAssertTrue(element("note").isHittable, "The keyboard hides the note")
        tap("save-day")
        expect("saved-phrase", says: "Really good day")
        expect("saved-note", says: "Fixed the kitchen light")

        app.terminate()
        app.launch()
        expect("saved-phrase", says: "Really good day")
        expect("saved-note", says: "Fixed the kitchen light")
        XCTAssertTrue(element("day-2026-12-21").label.contains("Really good day"))
    }

    func testEditAnOlderDay() {
        app.launchArguments.append("--demo")
        app.launch()
        tap("day-2026-12-17")
        expect("headline", says: "How was Thursday?")
        expect("saved-phrase", says: "Lost in my thoughts")
        tap("edit")
        expect("mood-picker", is: "Lost in my thoughts, 4 out of 10")
        choose(6)
        XCTAssertEqual(element("note").value as? String,
                       "Could not focus on anything. Kept replaying the same conversation.")
        tap("save-day")
        expect("saved-phrase", says: "Calm and steady")
        expect("saved-note", says: "Could not focus on anything. Kept replaying the same conversation.")
        tap("go-to-today")
        expect("headline", says: "How was today?")
    }

    func testBackingOutOfAnEditChangesNothing() {
        app.launchArguments.append("--demo")
        app.launch()
        tap("day-2026-12-20")
        expect("saved-phrase", says: "Really good day")
        tap("edit")
        choose(0)
        typeNote("Not this. ")
        tap("change-character")
        tap("cancel-edit")
        expect("saved-phrase", says: "Really good day")
        expect("saved-note", says: "Slow breakfast, long walk by the river, soup for dinner. Went to bed early for once.")
    }

    func testFillInAMissedDay() {
        app.launch()
        tap("day-2026-12-18")
        expect("headline", says: "How was Friday?")
        choose(5)
        tap("save-day")
        expect("saved-phrase", says: "Just a normal day")
        XCTAssertTrue(element("day-2026-12-18").label.contains("Just a normal day"))
        XCTAssertTrue(element("day-2026-12-21").label.contains("not logged"))
    }

    func testSwipeToTheNextCharacter() {
        app.launch()
        expect("mood-picker", is: "Just a normal day, 5 out of 10")
        let start = element("mood-picker").coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.3))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: -140, dy: 0)), withVelocity: .slow,
                    thenHoldForDuration: 0.3)
        expect("mood-picker", is: "Calm and steady, 6 out of 10")
        tap("day-2026-12-20")
        expect("headline", says: "How was yesterday?")
        expect("mood-picker", is: "Just a normal day, 5 out of 10")
    }

    func testALongNoteStaysEditableAndIsShownWhole() {
        app.launch()
        let note = (1...14).map { "Line \($0) of a long note about today" }.joined(separator: "\n")
        choose(6)
        typeNote(note)
        XCTAssertEqual(element("note").value as? String, note)
        XCTAssertTrue(element("save-day").isHittable, "The keyboard hides Save day")
        XCTAssertLessThanOrEqual(element("note").frame.maxY, element("save-day").frame.minY, "The note runs under Save day")
        attach("long-note")
        tap("save-day")
        expect("saved-note", says: note)
        scroll(to: "edit")
        XCTAssertTrue(element("edit").isHittable, "The card does not scroll to its end")
    }

    func testOpenADayOfThePreviousMonthInTheCalendar() {
        app.launchArguments.append("--demo")
        app.launch()
        XCTAssertTrue(element("tab-day").isSelected)
        tap("tab-calendar")
        expect("calendar-title", says: "December 2026")
        XCTAssertTrue(element("tab-calendar").isSelected)
        XCTAssertFalse(element("next-month").isEnabled)
        tap("previous-month")
        expect("calendar-title", says: "November 2026")
        tap("calendar-day-2026-11-20")
        expect("saved-phrase", says: "Absolute disaster")
        expect("saved-note", says: "Do not want to write about it. Just marking it.")
        XCTAssertTrue(element("day-2026-11-20").isSelected)
        XCTAssertFalse(element("calendar-title").exists)
        XCTAssertTrue(element("tab-day").isSelected)
    }

    func testTheDayTabReturnsToTheOpenDay() {
        app.launchArguments.append("--demo")
        app.launch()
        tap("day-2026-12-19")
        expect("headline", says: "How was Saturday?")
        tap("tab-calendar")
        XCTAssertTrue(element("calendar-day-2026-12-21").waitForExistence(timeout: 5))
        tap("tab-day")
        expect("headline", says: "How was Saturday?")
        expect("saved-phrase", says: "Best day of my life")
    }

    func testTheTabBarIsAbsentWhileEditingAndOnTheNoteStep() {
        app.launchArguments.append("--demo")
        app.launch()
        XCTAssertTrue(element("tab-day").waitForExistence(timeout: 5))
        choose(5)
        expect("note-phrase", says: "Just a normal day")
        XCTAssertTrue(element("tab-day").waitForNonExistence(timeout: 5))
        XCTAssertFalse(element("tab-calendar").exists)
        tap("save-day")
        expect("saved-phrase", says: "Just a normal day")
        XCTAssertTrue(element("tab-day").waitForExistence(timeout: 5))
        tap("edit")
        XCTAssertTrue(element("cancel-edit").waitForExistence(timeout: 5))
        XCTAssertTrue(element("tab-day").waitForNonExistence(timeout: 5))
        XCTAssertFalse(element("open-settings").exists)
        tap("cancel-edit")
        XCTAssertTrue(element("tab-day").waitForExistence(timeout: 5))
    }

    func testASavedReminderKeepsItsTimeAfterRelaunch() {
        app.launchArguments += ["--notifications", "unasked", "-AppleLocale", "en_GB"]
        app.launch()
        tap("open-settings")
        expect("reminder-switch", is: "0")
        XCTAssertFalse(element("reminder-time").exists)
        XCTAssertFalse(element("tab-day").exists)
        tap("reminder-switch")
        expect("reminder-switch", is: "1")
        chooseNext("reminder-hour")
        expect("reminder-hour", is: "22")
        chooseNext("reminder-minute")
        expect("reminder-minute", is: "05")
        XCTAssertFalse(element("reminder-time").exists, "Nothing is saved yet")
        tap("save-reminder")
        expect("reminder-time", is: "22:05")
        XCTAssertTrue(element("reminder-hour").waitForNonExistence(timeout: 5))
        XCTAssertTrue(element("settings-title").exists, "Saving stays in the settings")
        tap("close-settings")
        XCTAssertTrue(element("tab-day").waitForExistence(timeout: 5))
        tap("open-settings")
        expect("reminder-switch", is: "1")
        expect("reminder-time", is: "22:05")

        app.terminate()
        app.launchArguments = app.launchArguments.map { $0 == "unasked" ? "allowed" : $0 }
        app.launch()
        tap("open-settings")
        expect("reminder-switch", is: "1")
        expect("reminder-time", is: "22:05")
        tap("reminder-switch")
        expect("reminder-switch", is: "0")
        XCTAssertTrue(element("reminder-time").waitForNonExistence(timeout: 5))
    }

    func testATimeThatIsNotSavedDoesNotCount() {
        app.launchArguments += ["--notifications", "allowed", "-AppleLocale", "en_GB"]
        app.launch()
        tap("open-settings")
        tap("reminder-switch")
        chooseNext("reminder-hour")
        tap("close-settings")
        tap("open-settings")
        expect("reminder-switch", is: "0")
        tap("reminder-switch")
        tap("save-reminder")
        expect("reminder-time", is: "21:00")

        tap("change-reminder")
        chooseNext("reminder-hour")
        expect("reminder-hour", is: "22")
        tap("close-settings")
        tap("open-settings")
        expect("reminder-time", is: "21:00")
    }

    func testRefusedNotificationsShowTheWayToIPhoneSettings() {
        app.launchArguments += ["--notifications", "refused"]
        app.launch()
        tap("open-settings")
        expect("reminder-refused", says: "Notifications are off for Smoodge")
        XCTAssertTrue(element("open-iphone-settings").isHittable)
        XCTAssertFalse(element("reminder-switch").exists)
        XCTAssertFalse(element("reminder-time").exists)
    }

    func testADayCanHaveAnotherName() {
        app.launchArguments.append("--demo")
        app.launch()
        tap("open-settings")
        expect("names-bar", is: "Just a normal day, 5 out of 10")
        attach("names")
        tapColor(6, shown: 5, of: element("names-bar"), margin: 0)
        expect("day-name", is: "Calm and steady")
        XCTAssertFalse(element("original-name").exists)
        // Behind the last letter.
        element("day-name").coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.5)).tap()
        // The first keyboard after the simulator starts takes long to load.
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 30))
        element("day-name").typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 15) + "Slow and cozy")
        expect("names-bar", is: "Slow and cozy, 6 out of 10")
        expect("original-name", says: "Use “Calm and steady” again")
        attach("names-typing")
        XCTAssertTrue(element("day-name").isHittable, "The keyboard hides the name")
        XCTAssertTrue(element("names-bar").isHittable, "The keyboard hides the bar")
        element("day-name").typeText("\n")
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: 5))
        expect("day-name", is: "Slow and cozy")
        attach("names-renamed")
        // The keyboard moved the page up.
        app.swipeDown()
        tap("close-settings")
        tap("day-2026-12-18")
        expect("saved-phrase", says: "Slow and cozy")
        XCTAssertTrue(element("day-2026-12-18").label.contains("Slow and cozy"))

        app.terminate()
        app.launch()
        tap("day-2026-12-18")
        expect("saved-phrase", says: "Slow and cozy")
        tap("open-settings")
        expect("names-bar", is: "Just a normal day, 5 out of 10")
        tapColor(6, shown: 5, of: element("names-bar"), margin: 0)
        expect("day-name", is: "Slow and cozy")
        tap("original-name")
        expect("day-name", is: "Calm and steady")
        tap("close-settings")
        expect("saved-phrase", says: "Calm and steady")
    }

    func testDaysCanBeExportedOnceOneIsSaved() {
        app.launch()
        tap("open-settings")
        expect("export-summary", says: "Save your first day, then export it here.")
        XCTAssertFalse(element("export-csv").exists)
        tap("close-settings")
        choose(8)
        tap("save-day")
        expect("saved-phrase", says: "Really good day")
        tap("open-settings")
        expect("export-summary", says: "One file with every day, mood and note.")
        scroll(to: "export")
        XCTAssertTrue(element("export-csv").isSelected)
        tap("export-json")
        expect("export-purpose", says: "For other apps and scripts.")
        XCTAssertTrue(element("export-json").isSelected)
        XCTAssertFalse(element("export-csv").isSelected)
        XCTAssertTrue(element("export").isHittable)
    }

    func testExportOpensTheShareSheet() {
        app.launchArguments.append("--demo")
        app.launch()
        tap("open-settings")
        scroll(to: "export")
        tap("export-json")
        // What iOS calls the share sheet.
        XCTAssertFalse(element("ActivityListView").exists)
        tap("export")
        XCTAssertTrue(element("ActivityListView").waitForExistence(timeout: 15), "The share sheet did not open")
        attach("share-sheet")
    }

    private func expect(_ identifier: String, is value: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        XCTAssertTrue(target.waitForExistence(timeout: 5), "\(identifier) is missing", file: file, line: line)
        let matches = expectation(for: NSPredicate(format: "value == %@", value), evaluatedWith: target)
        wait(for: [matches], timeout: 5)
    }

    /// Taps the row under the chosen one.
    private func chooseNext(_ column: String) {
        let target = element(column)
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        // Lets the wheel finish opening.
        Thread.sleep(forTimeInterval: 1)
        target.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7)).tap()
    }

    /// Reaches the screens that need taps and attaches a picture of each one to the test result.
    func testScreenshots() {
        app.launchArguments = ["--in-memory", "--demo", "--today", "2026-12-21", "-AppleLocale", "en_GB"]
        app.launch()
        choose(8)
        typeNote("Fixed the kitchen light at last. Long call with an old friend.")
        attach("note")
        tap("save-day")
        expect("saved-phrase", says: "Really good day")
        tap("edit")
        tap("cancel-edit")
        expect("saved-phrase", says: "Really good day")
        attach("saved")

        let row = element("day-2026-12-20").frame.midY
        let older = element("day-2026-12-03")
        func point(_ x: CGFloat) -> XCUICoordinate {
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: app.frame.width * x, dy: row))
        }
        // A chip can exist while it is still left of the screen. Asking whether that one is hittable fails the test.
        for _ in 0..<12 where !(older.exists && older.frame.minX > 0) {
            point(0.2).press(forDuration: 0.05, thenDragTo: point(0.8))
        }
        tap("day-2026-12-03")
        expect("headline", says: "How was 3 December?")
        tap("edit")
        XCTAssertTrue(element("cancel-edit").waitForExistence(timeout: 5))
        attach("edit-older")
    }

    private func attach(_ name: String) {
        // Lets the last transition end.
        Thread.sleep(forTimeInterval: 1)
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = "v1-sim-\(name)"
        picture.lifetime = .keepAlways
        add(picture)
    }
}
