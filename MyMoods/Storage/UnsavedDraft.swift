import Foundation

/// A small file that holds the note in progress while the app is in the background.
struct UnsavedDraft {
    struct Content: Codable, Equatable {
        var day: DayKey
        var draft: Draft
    }

    let url: URL

    func read() -> Content? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Content.self, from: data)
    }

    func write(_ content: Content) {
        guard let data = try? JSONEncoder().encode(content) else { return }
        try? data.write(to: url, options: .atomic)
    }

    func clear() {
        try? FileManager.default.removeItem(at: url)
    }
}
