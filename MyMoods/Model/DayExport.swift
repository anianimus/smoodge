import Foundation

/// Every saved day in one file that other apps can open.
struct DayExport: Sendable {
    enum Format: String, CaseIterable, Identifiable, Sendable {
        case csv, txt, json

        var id: Self { self }
    }

    let format: Format
    let entries: [DayKey: Entry]
    let today: DayKey
    var names = MoodNames()
    var words = DayWords()

    var fileName: String { "Smoodge \(today.text).\(format.rawValue)" }

    func data() throws -> Data {
        switch format {
        // Excel takes UTF-8 for another encoding without the mark at the start, and breaks emoji and accents.
        case .csv: Data("\u{FEFF}\(table)".utf8)
        case .txt: Data("\u{FEFF}\(diary)".utf8)
        case .json: try json()
        }
    }

    private var days: [(day: DayKey, entry: Entry)] {
        entries.sorted { $0.key < $1.key }.map { (day: $0.key, entry: $0.value) }
    }

    /// One row per day, as RFC 4180 describes it.
    private var table: String {
        let rows = days.map { day, entry in
            [day.text, cell(entry.mood), String(entry.mood.rawValue), entry.note.map(quoted) ?? ""]
        }
        return ([["date", "mood", "score", "note"]] + rows).map { $0.joined(separator: ",") + "\r\n" }.joined()
    }

    /// The app's phrases are plain words, but the user's own names can hold anything.
    private func cell(_ mood: Mood) -> String {
        names.isOwn(mood) ? quoted(names[mood]) : names[mood]
    }

    /// Notes can hold commas, quotes and line breaks. `.literal` also finds a quote that an accent or emoji sign joins.
    private func quoted(_ text: String) -> String {
        "\"\(text.replacingOccurrences(of: "\"", with: "\"\"", options: .literal))\""
    }

    /// The days as someone would write them down.
    private var diary: String {
        days.map { day, entry in
            [words.withYear(day), names.spokenLabel(entry.mood), entry.note].compactMap { $0 }.joined(separator: "\n") + "\n"
        }
        .joined(separator: "\n")
    }

    private struct Row: Encodable {
        let date: DayKey
        let mood: String
        let score: Int
        let note: String?
    }

    private func json() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(days.map { day, entry in
            Row(date: day, mood: names[entry.mood], score: entry.mood.rawValue, note: entry.note)
        })
    }
}
