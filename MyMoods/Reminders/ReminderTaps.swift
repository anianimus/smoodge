import Observation
import UIKit
import UserNotifications

/// Hears from iOS when a reminder is tapped and holds its day until the screens open it.
@MainActor @Observable
final class ReminderTaps: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    var day: DayKey?

    /// A tap that starts the app is only delivered when the delegate is set before launching ends.
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                            withCompletionHandler completionHandler: @escaping () -> Void) {
        if response.actionIdentifier == UNNotificationDefaultActionIdentifier,
           let day = DayReminder.day(in: response.notification.request.identifier) {
            Task { @MainActor in self.day = day }
        }
        completionHandler()
    }

    /// The app already asks the question, so a reminder that is due while it is open stays silent.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                            withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([])
    }
}
