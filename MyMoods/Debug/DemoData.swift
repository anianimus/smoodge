#if DEBUG
/// Invented entries from the design prototype, for tests and screenshots. Today is 2026-12-21.
enum DemoData {
    static let today = DayKey("2026-12-21")!

    private static let november = [6,5,7,7,4,8,9,5,3,5,6,7,2,8,6,5,5,7,4,0,3,5,6,8,7,5,9,6,5,7]
    private static let december = [5,7,6,3,8,nil,4,5,7,2,5,9,nil,6,7,1,4,6,10,8]
    private static let notes = [
        "2026-12-20": "Slow breakfast, long walk by the river, soup for dinner. Went to bed early for once.",
        "2026-12-19": "Everyone came. We danced in the kitchen until two and nobody wanted to go home.",
        "2026-12-17": "Could not focus on anything. Kept replaying the same conversation.",
        "2026-12-16": "Missed the train, then the laptop died with the slides on it.",
        "2026-12-15": "Finished the whole list by four. That never happens.",
        "2026-12-12": "First snow. Bought a tree and carried it home on foot.",
        "2026-12-10": "Slept three hours. Coffee did the rest.",
        "2026-12-04": "Tired in a way that sleep does not fix.",
        "2026-11-20": "Do not want to write about it. Just marking it.",
    ]

    static var entries: [DayKey: Entry] {
        let first = DayKey("2026-11-01")!
        var result: [DayKey: Entry] = [:]
        for (offset, score) in (november + december).enumerated() {
            guard let score, let mood = Mood(rawValue: score) else { continue }
            let day = first.adding(days: offset)
            result[day] = Entry(mood: mood, note: notes[day.text])
        }
        return result
    }
}
#endif
