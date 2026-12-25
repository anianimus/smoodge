import XCTest

/// The main journeys through the screens, one test each. MyMoodsTests checks everything that needs no taps.
@MainActor
final class MyMoodsUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    func testLogTodayAndReadItAfterRelaunch() {
        // A new store on disk, so the relaunch reads real saved data.
        launch("--store", "UITest-\(UUID().uuidString)")
        expect("headline", says: "How was today?")
        chooseTheBestDay()
        expect("note-phrase", says: "Best day of my life")
        tap("note")
        element("note").typeText("Fixed the kitchen light")
        tap("save-day")
        expect("saved-phrase", says: "Best day of my life")
        expect("saved-note", says: "Fixed the kitchen light")

        app.terminate()
        app.launch()
        expect("saved-phrase", says: "Best day of my life")
        expect("saved-note", says: "Fixed the kitchen light")
    }

    func testFillInAMissedDayAndChangeIt() {
        launch("--in-memory")
        tap("day-2026-12-18")
        expect("headline", says: "How was Friday?")
        tap("choose")
        tap("save-day")
        expect("saved-phrase", says: "Just a normal day")
        openEditor()
        chooseTheBestDay()
        tap("save-day")
        expect("saved-phrase", says: "Best day of my life")
    }

    func testOpenAPastDayFromTheCalendar() {
        launch("--in-memory", "--demo")
        tap("tab-calendar")
        expect("calendar-title", says: "December 2026")
        tap("previous-month")
        expect("calendar-title", says: "November 2026")
        tap("calendar-day-2026-11-20")
        expect("saved-phrase", says: "Absolute disaster")
        expect("saved-note", says: "Do not want to write about it. Just marking it.")
    }

    func testSetADailyReminder() {
        launch("--in-memory")
        tap("open-settings")
        tap("reminder-switch")
        tap("save-reminder")
        expect("reminder-time", is: "21:00")
    }

    /// Starts with the same day, language, clock and notification permission on every simulator.
    private func launch(_ arguments: String...) {
        app.launchArguments = ["--today", "2026-12-21", "--notifications", "unasked",
                               "-AppleLanguages", "(en)", "-AppleLocale", "en_GB"] + arguments
        app.launch()
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    /// Looks at once and then often, so a wait ends as soon as it can. The limit only matters on a busy Mac.
    private func eventually(within seconds: TimeInterval = 15, _ isTrue: () -> Bool) -> Bool {
        let end = Date.now + seconds
        while !isTrue() {
            guard Date.now < end else { return false }
            Thread.sleep(forTimeInterval: 0.1)
        }
        return true
    }

    private func tap(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        let isReady = eventually { target.exists && target.isHittable }
        XCTAssertTrue(isReady, "\(identifier) is missing or covered", file: file, line: line)
        target.tap()
    }

    private func expect(_ identifier: String, says text: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        let matches = eventually { target.exists && target.label == text }
        XCTAssertTrue(matches, target.exists ? "\(identifier) says \(target.label)" : "\(identifier) is missing",
                      file: file, line: line)
    }

    private func expect(_ identifier: String, is value: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        let matches = eventually { target.exists && target.value as? String == value }
        XCTAssertTrue(matches, target.exists ? "\(identifier) is \(target.value ?? "empty")" : "\(identifier) is missing",
                      file: file, line: line)
    }

    /// Taps the last color on the bar and chooses its character.
    private func chooseTheBestDay(file: StaticString = #filePath, line: UInt = #line) {
        let picker = element("mood-picker")
        XCTAssertTrue(eventually { picker.exists }, "The picker is missing", file: file, line: line)
        // The last color starts 20 from the picker's right edge and is at least 22 wide. Its middle is 52 above the end.
        picker.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 1)).withOffset(CGVector(dx: -30, dy: -52)).tap()
        expect("mood-picker", is: "Best day of my life, 10 out of 10", file: file, line: line)
        tap("choose", file: file, line: line)
    }

    /// Taps Edit until the editor opens. The app ignores taps while a character still flies to its saved card.
    private func openEditor(file: StaticString = #filePath, line: UInt = #line) {
        let edit = element("edit")
        let isOpen = eventually {
            if element("cancel-edit").exists { return true }
            if edit.exists, edit.isHittable { edit.tap() }
            return false
        }
        XCTAssertTrue(isOpen, "Edit does not open the editor", file: file, line: line)
    }
}
