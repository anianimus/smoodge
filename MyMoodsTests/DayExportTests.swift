import XCTest
@testable import MyMoods

final class DayExportTests: XCTestCase {
    private let today = DayKey("2026-12-21")!
    private let entries = [
        DayKey("2026-12-20")!: Entry(mood: .reallyGoodDay, note: "Soup, bread and \"one\" cake 🫖\nthen Zoë called"),
        DayKey("2025-01-03")!: Entry(mood: .absoluteDisaster, note: nil),
    ]

    private func export(_ format: DayExport.Format, _ entries: [DayKey: Entry]? = nil,
                        names: MoodNames = MoodNames()) -> DayExport {
        DayExport(format: format, entries: entries ?? self.entries, today: today, names: names,
                  words: DayWords(locale: Locale(identifier: "en_GB")))
    }

    private func text(_ export: DayExport) throws -> String {
        String(decoding: try export.data(), as: UTF8.self)
    }

    func testTheSpreadsheetHasOneRowPerDayOldestFirst() throws {
        XCTAssertEqual(try text(export(.csv)), """
        \u{FEFF}date,mood,score,note\r
        2025-01-03,Absolute disaster,0,\r
        2026-12-20,Really good day,8,"Soup, bread and ""one"" cake 🫖
        then Zoë called"\r

        """)
    }

    func testAQuoteJoinedToAnotherCharacterCannotEndACell() throws {
        let note = "\"\u{301}, next\r\nline"
        XCTAssertTrue(try text(export(.csv, [today: Entry(mood: .normalDay, note: note)]))
            .utf8.elementsEqual("\u{FEFF}date,mood,score,note\r\n2026-12-21,Just a normal day,5,\"\"\"\u{301}, next\r\nline\"\r\n".utf8))
    }

    func testDaysHaveTheNamesTheUserGaveThem() throws {
        var names = MoodNames()
        names.rename(.reallyGoodDay, to: "Good, \"really\"")
        let day = [today: Entry(mood: .reallyGoodDay, note: nil)]
        XCTAssertEqual(try text(export(.csv, day, names: names)),
                       "\u{FEFF}date,mood,score,note\r\n2026-12-21,\"Good, \"\"really\"\"\",8,\r\n")
        XCTAssertEqual(try text(export(.txt, day, names: names)),
                       "\u{FEFF}Monday, 21 December 2026\nGood, \"really\", 8 out of 10\n")
        XCTAssertTrue(try text(export(.json, day, names: names)).contains(#""mood" : "Good, \"really\"""#))
    }

    func testTheTextReadsLikeADiary() throws {
        XCTAssertEqual(try text(export(.txt)), """
        \u{FEFF}Friday, 3 January 2025
        Absolute disaster, 0 out of 10

        Sunday, 20 December 2026
        Really good day, 8 out of 10
        Soup, bread and "one" cake 🫖
        then Zoë called

        """)
    }

    func testTheDataKeepsEveryDayAndNoteWhole() throws {
        struct Row: Decodable, Equatable {
            var date: DayKey
            var mood: String
            var score: Int
            var note: String?
        }
        XCTAssertEqual(try JSONDecoder().decode([Row].self, from: export(.json).data()), [
            Row(date: DayKey("2025-01-03")!, mood: "Absolute disaster", score: 0, note: nil),
            Row(date: DayKey("2026-12-20")!, mood: "Really good day", score: 8,
                note: "Soup, bread and \"one\" cake 🫖\nthen Zoë called"),
        ])
    }

    func testANewFileReplacesTheOneBefore() throws {
        let folder = ExportFolder(url: .temporaryDirectory.appending(path: UUID().uuidString))
        addTeardownBlock { try? FileManager.default.removeItem(at: folder.url) }
        let first = try folder.write(export(.csv))
        XCTAssertEqual(first.lastPathComponent, "Smoodge 2026-12-21.csv")
        let second = try folder.write(export(.json))
        XCTAssertEqual(try Data(contentsOf: second), try export(.json).data())
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: folder.url.path()), ["Smoodge 2026-12-21.json"])
    }
}
