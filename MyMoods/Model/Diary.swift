import Foundation
import Observation

/// What the user is choosing before it is saved.
struct Draft: Codable, Equatable {
    var mood: Mood
    var note: String
}

/// The state behind the screens: which day is open, what is stored and what is being written.
@MainActor @Observable
final class Diary {
    nonisolated static let minimumDaysBack = 60

    private(set) var entries: [DayKey: Entry]
    private(set) var today: DayKey
    private(set) var selected: DayKey
    /// The unsaved choice. It never touches `entries` until `save()` succeeds.
    private(set) var draft: Draft?
    /// True while a stored entry is being changed.
    private(set) var isEditing = false
    /// True on the note step.
    private(set) var isWriting = false
    private(set) var names: MoodNames
    var saveFailed = false

    @ObservationIgnored private let store: any EntryStore
    @ObservationIgnored private let unsaved: UnsavedDraft?
    @ObservationIgnored private let namesFile: MoodNamesFile?
    @ObservationIgnored private let currentDay: () -> DayKey

    init(store: any EntryStore, unsaved: UnsavedDraft? = nil, namesFile: MoodNamesFile? = nil,
         currentDay: @escaping () -> DayKey) throws {
        self.store = store
        self.unsaved = unsaved
        self.namesFile = namesFile
        self.currentDay = currentDay
        names = namesFile?.read() ?? MoodNames()
        entries = try store.load()
        let day = currentDay()
        today = day
        selected = day
        if let kept = unsaved?.read(), kept.day <= day {
            selected = kept.day
            draft = kept.draft
            isEditing = entries[kept.day] != nil
            isWriting = true
        }
    }

    var entry: Entry? { entries[selected] }
    var showsEntry: Bool { entry != nil && !isEditing }

    /// Every day the chip row offers, oldest first, ending today.
    var days: [DayKey] { Self.days(today: today, oldest: entries.keys.min()) }

    nonisolated static func days(today: DayKey, oldest: DayKey?) -> [DayKey] {
        let start = min(today.adding(days: -minimumDaysBack), oldest ?? today)
        return (0...start.days(until: today)).map { start.adding(days: $0) }
    }

    func select(_ day: DayKey) {
        guard day <= today, day != selected else { return }
        selected = day
        dropDraft()
    }

    /// Opens the day of a tapped reminder, unless something is being written. That stays open, so nothing typed is lost.
    func openReminded(_ day: DayKey) {
        refreshToday()
        guard draft == nil else { return }
        select(day)
    }

    func edit() {
        guard let entry else { return }
        draft = Draft(mood: entry.mood, note: entry.note ?? "")
        isEditing = true
    }

    /// Picks a character, keeping any note already typed.
    func pick(_ mood: Mood) {
        draft = Draft(mood: mood, note: draft?.note ?? "")
        isWriting = true
    }

    func write(_ note: String) {
        draft?.note = note
    }

    func changeCharacter() {
        isWriting = false
    }

    func cancelEdit() {
        dropDraft()
        if selected > today { selected = today }
    }

    /// Stores the draft. On failure the draft stays, so nothing typed is lost.
    @discardableResult
    func save() -> Bool {
        guard let draft else { return false }
        let note = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
        let entry = Entry(mood: draft.mood, note: note.isEmpty ? nil : note)
        do {
            try store.save(entry, on: selected)
        } catch {
            saveFailed = true
            return false
        }
        entries[selected] = entry
        dropDraft()
        if selected > today { selected = today }
        return true
    }

    /// Gives a mood another name on every screen and in the export. Entries keep only the mood, so saved days follow.
    func rename(_ mood: Mood, to text: String) {
        var renamed = names
        renamed.rename(mood, to: text)
        guard renamed != names else { return }
        names = renamed
        namesFile?.write(names)
    }

    /// Catches up with the calendar, for example after midnight. A draft stays on the day it was started for.
    func refreshToday() {
        let day = currentDay()
        guard day != today else { return }
        let wasOnToday = selected == today
        today = day
        if draft == nil, wasOnToday || selected > day { selected = day }
    }

    /// Keeps unsaved work on disk in case iOS closes the app in the background.
    func keepUnsavedWork() {
        let stored = entry.map { Draft(mood: $0.mood, note: $0.note ?? "") }
        if let draft, draft != stored {
            unsaved?.write(.init(day: selected, draft: draft))
        } else {
            unsaved?.clear()
        }
    }

    private func dropDraft() {
        draft = nil
        isEditing = false
        isWriting = false
        unsaved?.clear()
    }
}
