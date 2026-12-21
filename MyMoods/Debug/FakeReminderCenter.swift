#if DEBUG
/// Stands in for the iPhone's notifications in tests and screenshots. Asking answers "allowed" without an alert.
@MainActor
final class FakeReminderCenter: ReminderCenter {
    var status: ReminderPermission
    var answer = ReminderPermission.allowed
    private(set) var pending: [DayReminder] = []
    private(set) var timesAsked = 0
    private(set) var timesCleared = 0

    init(_ status: ReminderPermission) {
        self.status = status
    }

    func permission() async -> ReminderPermission { status }

    func ask() async -> ReminderPermission {
        timesAsked += 1
        status = answer
        return status
    }

    func replacePending(with reminders: [DayReminder]) async { pending = reminders }
    func clearDelivered() async { timesCleared += 1 }
}
#endif
