/// What the user calls each day. A mood without a name of its own keeps the app's phrase.
struct MoodNames: Equatable, Sendable {
    /// The longest name in characters. It still fits the note step and the saved day in large letters.
    static let longest = 30

    private var own: [Mood: String] = [:]

    subscript(mood: Mood) -> String { own[mood] ?? mood.phrase }

    func isOwn(_ mood: Mood) -> Bool { own[mood] != nil }

    func spokenLabel(_ mood: Mood) -> String { "\(self[mood]), \(mood.rawValue) out of 10" }

    /// Nothing but spaces, or the app's phrase itself, brings that phrase back.
    mutating func rename(_ mood: Mood, to text: String) {
        let line = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        let name = line.prefix(Self.longest).split(separator: " ").joined(separator: " ")
        own[mood] = name.isEmpty || name == mood.phrase ? nil : name
    }
}

extension MoodNames: Codable {
    /// Only the user's own names, each under its mood's score.
    init(from decoder: any Decoder) throws {
        for (score, name) in try decoder.singleValueContainer().decode([String: String].self) {
            guard let mood = Int(score).flatMap(Mood.init(rawValue:)) else { continue }
            rename(mood, to: name)
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(Dictionary(uniqueKeysWithValues: own.map { (String($0.key.rawValue), $0.value) }))
    }
}
