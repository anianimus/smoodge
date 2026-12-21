import Foundation
import Observation

/// The daily reminder: what the user wants, whether iOS allows it and which days are planned.
@MainActor @Observable
final class Reminder {
    nonisolated static let daysAhead = 30

    private(set) var choice: ReminderChoice
    private(set) var permission = ReminderPermission.unasked

    @ObservationIgnored private let center: any ReminderCenter
    @ObservationIgnored private let file: ReminderFile?
    @ObservationIgnored private let currentDay: () -> DayKey
    /// Minutes since midnight.
    @ObservationIgnored private let currentMinute: () -> Int
    @ObservationIgnored private let isSaved: (DayKey) -> Bool
    @ObservationIgnored private var refreshing: Task<Void, Never>?
    @ObservationIgnored private var isStale = false

    init(center: any ReminderCenter, file: ReminderFile? = nil, currentDay: @escaping () -> DayKey,
         currentMinute: @escaping () -> Int, isSaved: @escaping (DayKey) -> Bool) {
        self.center = center
        self.file = file
        self.currentDay = currentDay
        self.currentMinute = currentMinute
        self.isSaved = isSaved
        choice = file?.read() ?? ReminderChoice()
    }

    var isOn: Bool { choice.isWanted && permission == .allowed }

    /// How many days from today the next reminder comes, or nil when none is planned.
    var daysUntilNext: Int? {
        guard isOn, let next = planned.first else { return nil }
        return currentDay().days(until: next.day)
    }

    /// Turns the reminder on at this time and returns once it is planned. Asks iOS the first time.
    /// The wish is kept when iOS refuses, so the reminder starts once the user allows it.
    func save(hour: Int, minute: Int) async {
        choice = ReminderChoice(isWanted: true, hour: hour, minute: minute)
        file?.write(choice)
        permission = await center.permission()
        if permission == .unasked { permission = await center.ask() }
        await refresh().value
    }

    func turnOff() {
        choice.isWanted = false
        file?.write(choice)
        refresh()
    }

    /// Remembers that the user wants the reminder, without asking iOS.
    func want() {
        choice.isWanted = true
        file?.write(choice)
    }

    /// Reminders that were already shown have done their work once the app is open or the day is saved.
    @discardableResult
    func clearDeliveredAndRefresh() -> Task<Void, Never> {
        let refreshing = refresh()
        return Task {
            await center.clearDelivered()
            await refreshing.value
        }
    }

    /// Reads the permission again and plans the coming days.
    /// One run at a time: a call during a run makes it start over, so the last state always wins.
    @discardableResult
    func refresh() -> Task<Void, Never> {
        isStale = true
        if let refreshing { return refreshing }
        let task = Task {
            while isStale {
                isStale = false
                permission = await center.permission()
                await center.replacePending(with: isOn ? planned : [])
            }
            refreshing = nil
        }
        refreshing = task
        return task
    }

    /// The next days without an entry whose time is still to come.
    private var planned: [DayReminder] {
        let today = currentDay()
        let hasPassed = choice.hour * 60 + choice.minute <= currentMinute()
        return (0..<Self.daysAhead)
            .filter { $0 > 0 || !hasPassed }
            .map { today.adding(days: $0) }
            .filter { !isSaved($0) }
            .map { DayReminder(day: $0, hour: choice.hour, minute: choice.minute) }
    }
}
