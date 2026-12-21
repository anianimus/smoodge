import Foundation

/// What the user chose in Settings. It says nothing about whether iOS allows notifications.
struct ReminderChoice: Codable, Equatable {
    var isWanted = false
    var hour = 21
    var minute = 0
}

/// A small file next to the store that holds the reminder's switch and time.
struct ReminderFile {
    let url: URL

    /// The stored choice, or nil when there is none or it cannot be used.
    func read() -> ReminderChoice? {
        guard let data = try? Data(contentsOf: url),
              let choice = try? JSONDecoder().decode(ReminderChoice.self, from: data),
              (0..<24).contains(choice.hour), (0..<60).contains(choice.minute)
        else { return nil }
        return choice
    }

    func write(_ choice: ReminderChoice) {
        guard let data = try? JSONEncoder().encode(choice) else { return }
        try? data.write(to: url, options: .atomic)
    }
}
