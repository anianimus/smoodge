import XCTest
@testable import MyMoods

final class MoodNamesTests: XCTestCase {
    func testADayHasTheAppsPhraseUntilItGetsAName() {
        var names = MoodNames()
        XCTAssertEqual(Mood.allCases.map { names[$0] }, Mood.allCases.map(\.phrase))
        names.rename(.calmAndSteady, to: "Slow and cozy")
        XCTAssertEqual(names[.calmAndSteady], "Slow and cozy")
        XCTAssertEqual(names.spokenLabel(.calmAndSteady), "Slow and cozy, 6 out of 10")
        XCTAssertTrue(names.isOwn(.calmAndSteady))
        XCTAssertFalse(names.isOwn(.productiveDay))
        XCTAssertEqual(names.spokenLabel(.productiveDay), "Productive day, 7 out of 10")
    }

    func testANameIsOneTidyLineOfThirtyCharacters() {
        var names = MoodNames()
        names.rename(.heavyDay, to: "  Low \n and\tslow ")
        XCTAssertEqual(names[.heavyDay], "Low and slow")
        names.rename(.heavyDay, to: String(repeating: "👩‍👧", count: 31))
        XCTAssertEqual(names[.heavyDay], String(repeating: "👩‍👧", count: 30))
        names.rename(.heavyDay, to: String(repeating: "a", count: 29) + " bc")
        XCTAssertEqual(names[.heavyDay], String(repeating: "a", count: 29), "The cut leaves no space at the end")
    }

    func testAnEmptyNameOrThePhraseItselfBringsThePhraseBack() {
        for text in ["", " \n ", "Heavy day", " Heavy  day "] {
            var names = MoodNames()
            names.rename(.heavyDay, to: "Low and slow")
            names.rename(.heavyDay, to: text)
            XCTAssertEqual(names[.heavyDay], "Heavy day")
            XCTAssertEqual(names, MoodNames(), "\"\(text)\" is not kept as a name")
        }
    }

    func testOnlyOwnNamesAreStored() throws {
        var names = MoodNames()
        names.rename(.calmAndSteady, to: "Slow and cozy")
        let data = try JSONEncoder().encode(names)
        XCTAssertEqual(String(decoding: data, as: UTF8.self), #"{"6":"Slow and cozy"}"#)
        XCTAssertEqual(try JSONDecoder().decode(MoodNames.self, from: data), names)
        let odd = Data(#"{"6":" Slow and cozy ","11":"No such day","x":"Nor this","5":""}"#.utf8)
        XCTAssertEqual(try JSONDecoder().decode(MoodNames.self, from: odd), names)
    }
}
