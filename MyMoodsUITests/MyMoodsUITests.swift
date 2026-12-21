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

    private func typeNote(_ text: String) {
        tap("note")
        element("note").typeText(text)
    }

    func testLogTodayWithNoteAndSeeItAfterRelaunch() {
        app.launch()
        expect("headline", says: "How was today?")
        tap("mood-8")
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
        XCTAssertTrue(element("mood-4").waitForExistence(timeout: 5))
        XCTAssertTrue(element("mood-4").isSelected)
        tap("mood-6")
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
        tap("mood-0")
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
        tap("mood-5")
        tap("save-day")
        expect("saved-phrase", says: "Just a normal day")
        XCTAssertTrue(element("day-2026-12-18").label.contains("Just a normal day"))
        XCTAssertTrue(element("day-2026-12-21").label.contains("not logged"))
    }
}
