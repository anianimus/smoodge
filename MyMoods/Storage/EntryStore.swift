import Foundation
import SwiftData

/// One saved day.
struct Entry: Equatable, Sendable {
    var mood: Mood
    var note: String?
}

@MainActor
protocol EntryStore {
    func load() throws -> [DayKey: Entry]
    func save(_ entry: Entry, on day: DayKey) throws
}

@Model
final class StoredEntry {
    /// "yyyy-MM-dd", see `DayKey`. Unique, so a day has one entry.
    @Attribute(.unique) var day: String
    var mood: Int
    var note: String?

    init(day: String, mood: Int, note: String?) {
        self.day = day
        self.mood = mood
        self.note = note
    }
}

/// Keeps entries on this iPhone only.
@MainActor
final class DiskEntryStore: EntryStore {
    struct UnreadableEntry: Error {}

    private let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    /// Opens the store at `url`, or one in memory when it is nil.
    init(url: URL?) throws {
        let schema = Schema([StoredEntry.self])
        let configuration: ModelConfiguration
        if let url {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            configuration = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        } else {
            configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        }
        container = try ModelContainer(for: schema, configurations: configuration)
        context.autosaveEnabled = false
    }

    func load() throws -> [DayKey: Entry] {
        var entries: [DayKey: Entry] = [:]
        for stored in try context.fetch(FetchDescriptor<StoredEntry>()) {
            guard let day = DayKey(stored.day), let mood = Mood(rawValue: stored.mood) else { throw UnreadableEntry() }
            entries[day] = Entry(mood: mood, note: stored.note)
        }
        return entries
    }

    func save(_ entry: Entry, on day: DayKey) throws {
        let key = day.text
        do {
            let match = FetchDescriptor<StoredEntry>(predicate: #Predicate { $0.day == key })
            if let stored = try context.fetch(match).first {
                stored.mood = entry.mood.rawValue
                stored.note = entry.note
            } else {
                context.insert(StoredEntry(day: key, mood: entry.mood.rawValue, note: entry.note))
            }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
