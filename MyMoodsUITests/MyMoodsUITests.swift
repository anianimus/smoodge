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
        typeNote("Fixed the kitchen light")
        saveDay()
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
        saveDay()
        expect("saved-phrase", says: "Just a normal day")
        tap("edit", until: { element("cancel-edit").exists })
        chooseTheBestDay()
        saveDay()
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

    /// Taps once the element stands still, because a month of the calendar slides in.
    private func tap(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        var before = CGRect.null
        let isReady = eventually {
            guard target.exists, target.isHittable else { return false }
            defer { before = target.frame }
            return target.frame == before
        }
        XCTAssertTrue(isReady, "\(identifier) is missing, covered or moving", file: file, line: line)
        target.tap()
    }

    /// Taps again until it has an effect. The app ignores taps while a character flies from one screen to the next.
    private func tap(_ identifier: String, until isDone: () -> Bool, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(identifier)
        let hasEffect = eventually {
            if target.exists, target.isHittable { target.tap() }
            return eventually(within: 1, isDone)
        }
        XCTAssertTrue(hasEffect, "Tapping \(identifier) has no effect", file: file, line: line)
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

    private func typeNote(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        // XCTest needs this focus to type. It does not need a keyboard on the screen.
        let focused = app.textViews.matching(NSPredicate(format: "identifier == 'note' AND hasKeyboardFocus == 1")).firstMatch
        tap("note", until: { focused.exists }, file: file, line: line)
        element("note").typeText(text)
    }

    private func saveDay(file: StaticString = #filePath, line: UInt = #line) {
        tap("save-day", until: { element("saved-phrase").exists }, file: file, line: line)
    }
}
