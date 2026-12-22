import UserNotifications

/// Local notifications on this iPhone. Nothing is sent anywhere.
struct SystemReminderCenter: ReminderCenter {
    private var center: UNUserNotificationCenter { .current() }

    func permission() async -> ReminderPermission {
        switch await center.notificationSettings().authorizationStatus {
        case .notDetermined: .unasked
        case .denied: .refused
        default: .allowed
        }
    }

    func ask() async -> ReminderPermission {
        _ = try? await center.requestAuthorization(options: [.alert, .sound])
        return await permission()
    }

    func replacePending(with reminders: [DayReminder]) async {
        let wanted = Set(reminders.map(\.identifier))
        let pending = await center.pendingNotificationRequests().map(\.identifier)
        center.removePendingNotificationRequests(withIdentifiers: pending.filter {
            DayReminder.day(in: $0) != nil && !wanted.contains($0)
        })
        for reminder in reminders { try? await center.add(Self.request(for: reminder)) }
    }

    func clearDelivered() async {
        let delivered = await center.deliveredNotifications().map(\.request.identifier)
        center.removeDeliveredNotifications(withIdentifiers: delivered.filter { DayReminder.day(in: $0) != nil })
    }

    /// Never holds a mood or a note, because it shows on the lock screen.
    static func request(for reminder: DayReminder) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "How was your day?"
        content.body = "Catch a little piece of today before it goes."
        content.sound = .default
        // Without a time zone the hour stays local when the user travels.
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .autoupdatingCurrent
        let moment = DateComponents(calendar: calendar, year: reminder.day.year, month: reminder.day.month,
                                    day: reminder.day.dayOfMonth, hour: reminder.hour, minute: reminder.minute)
        return UNNotificationRequest(identifier: reminder.identifier, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: moment, repeats: false))
    }
}
