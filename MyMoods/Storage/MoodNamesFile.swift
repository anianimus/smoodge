import Foundation

/// A small file next to the store that holds the names the user gave to days.
struct MoodNamesFile {
    let url: URL

    /// The stored names, or nil when there are none or they cannot be read.
    func read() -> MoodNames? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(MoodNames.self, from: data)
    }

    func write(_ names: MoodNames) {
        guard let data = try? JSONEncoder().encode(names) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
