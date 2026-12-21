import Foundation

enum ReminderPermission: String {
    case unasked, allowed, refused
}

/// One notification for one day, at a local time.
struct DayReminder: Equatable, Sendable {
    var day: DayKey
    var hour: Int
    var minute: Int

    static let prefix = "reminder-"
    var identifier: String { Self.prefix + day.text }

    /// The day in the identifier of a reminder, or nil for any other notification.
    static func day(in identifier: String) -> DayKey? {
        guard identifier.hasPrefix(prefix) else { return nil }
        return DayKey(String(identifier.dropFirst(prefix.count)))
    }
}

/// The part of the iPhone's notifications that the reminder needs.
@MainActor
protocol ReminderCenter {
    func permission() async -> ReminderPermission
    /// Shows the iOS question the first time. Returns the permission afterwards.
    func ask() async -> ReminderPermission
    /// Makes these the only pending reminders. Other notifications stay.
    func replacePending(with reminders: [DayReminder]) async
    func clearDelivered() async
}
