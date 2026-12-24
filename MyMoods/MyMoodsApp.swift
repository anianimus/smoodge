import SwiftUI

@main
struct MyMoodsApp: App {
    @UIApplicationDelegateAdaptor private var taps: ReminderTaps
    @State private var opened = OpenedDiary()

    var body: some Scene {
        WindowGroup {
            Group {
                if let diary = opened.diary, let reminder = opened.reminder {
                    RootView(diary: diary, reminder: reminder, taps: taps)
                } else {
                    CannotOpenView { opened = OpenedDiary() }
                }
            }
            .preferredColorScheme(.light)
        }
    }
}

/// The diary and its reminder, or nil when the store on this iPhone could not be opened. Nothing is ever wiped or replaced.
@MainActor
struct OpenedDiary {
    let diary: Diary?
    let reminder: Reminder?

    init(options: LaunchOptions = LaunchOptions()) {
        do {
            let folder = URL.applicationSupportDirectory
            let store = try DiskEntryStore(url: options.inMemory ? nil : folder.appending(path: "\(options.storeName).store"))
            #if DEBUG
            if options.demo {
                for (day, entry) in DemoData.entries { try store.save(entry, on: day) }
            }
            #endif
            let fixedToday = options.today
            let currentDay = { fixedToday ?? DayKey(.now, in: .current) }
            let diary = try Diary(
                store: store,
                unsaved: options.inMemory ? nil : UnsavedDraft(url: folder.appending(path: "\(options.storeName)-draft.json")),
                namesFile: options.inMemory ? nil : MoodNamesFile(url: folder.appending(path: "\(options.storeName)-names.json")),
                currentDay: currentDay
            )
            self.diary = diary
            reminder = Reminder(
                center: options.reminderCenter,
                file: options.inMemory ? nil : ReminderFile(url: folder.appending(path: "\(options.storeName)-reminder.json")),
                currentDay: currentDay,
                currentMinute: {
                    let now = Calendar.current.dateComponents([.hour, .minute], from: .now)
                    return (now.hour ?? 0) * 60 + (now.minute ?? 0)
                },
                isSaved: { diary.entries[$0] != nil }
            )
        } catch {
            diary = nil
            reminder = nil
        }
    }
}

/// Launch arguments for tests and screenshots. Release builds ignore them.
struct LaunchOptions {
    var inMemory = false
    var demo = false
    var today: DayKey?
    /// Still the app's first name. A new one would leave the saved days behind.
    var storeName = "MyMoods"
    /// Replaces the iPhone's notifications with a fake that has this permission.
    var notifications: ReminderPermission?

    init(arguments: [String] = ProcessInfo.processInfo.arguments) {
        #if DEBUG
        func value(after flag: String) -> String? {
            guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
            return arguments[index + 1]
        }
        inMemory = arguments.contains("--in-memory")
        demo = arguments.contains("--demo")
        today = value(after: "--today").flatMap { DayKey($0) }
        storeName = value(after: "--store") ?? storeName
        notifications = value(after: "--notifications").flatMap { ReminderPermission(rawValue: $0) }
        #endif
    }

    @MainActor var reminderCenter: any ReminderCenter {
        #if DEBUG
        if let notifications { return FakeReminderCenter(notifications) }
        #endif
        return SystemReminderCenter()
    }
}
