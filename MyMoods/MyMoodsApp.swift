import SwiftUI

@main
struct MyMoodsApp: App {
    @State private var opened = OpenedDiary()

    var body: some Scene {
        WindowGroup {
            Group {
                if let diary = opened.diary {
                    RootView(diary: diary)
                } else {
                    CannotOpenView { opened = OpenedDiary() }
                }
            }
            .preferredColorScheme(.light)
        }
    }
}

/// The diary, or nil when the store on this iPhone could not be opened. Nothing is ever wiped or replaced.
@MainActor
struct OpenedDiary {
    let diary: Diary?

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
            diary = try Diary(
                store: store,
                unsaved: options.inMemory ? nil : UnsavedDraft(url: folder.appending(path: "\(options.storeName)-draft.json")),
                currentDay: { fixedToday ?? DayKey(.now, in: .current) }
            )
        } catch {
            diary = nil
        }
    }
}

/// Launch arguments for tests and screenshots. Release builds ignore them.
struct LaunchOptions {
    var inMemory = false
    var demo = false
    var today: DayKey?
    var storeName = "MyMoods"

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
        #endif
    }
}
