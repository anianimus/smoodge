import SwiftUI

/// How a day was overall, from 0 (worst) to 10 (best).
enum Mood: Int, CaseIterable, Identifiable, Codable, Sendable {
    case absoluteDisaster, everythingWentWrong, barelyGotThrough, heavyDay, lostInMyThoughts
    case normalDay, calmAndSteady, productiveDay, reallyGoodDay, wonderfulDay, bestDayOfMyLife

    var id: Int { rawValue }

    /// The app's name for the day. `MoodNames` has the one to show.
    var phrase: String {
        switch self {
        case .absoluteDisaster: "Absolute disaster"
        case .everythingWentWrong: "Everything went wrong"
        case .barelyGotThrough: "Barely got through"
        case .heavyDay: "Heavy day"
        case .lostInMyThoughts: "Lost in my thoughts"
        case .normalDay: "Just a normal day"
        case .calmAndSteady: "Calm and steady"
        case .productiveDay: "Productive day"
        case .reallyGoodDay: "Really good day"
        case .wonderfulDay: "Wonderful day"
        case .bestDayOfMyLife: "Best day of my life"
        }
    }

    var hex: UInt32 {
        switch self {
        case .absoluteDisaster: 0xE5392B
        case .everythingWentWrong: 0xF2572B
        case .barelyGotThrough: 0xF97F35
        case .heavyDay: 0xF9A01B
        case .lostInMyThoughts: 0xF7C531
        case .normalDay: 0xA8DB50
        case .calmAndSteady: 0x3DAA63
        case .productiveDay: 0x5BB8F5
        case .reallyGoodDay: 0x4A82F0
        case .wonderfulDay: 0xA77BE0
        case .bestDayOfMyLife: 0xF283BC
        }
    }

    var color: Color { Color(hex: hex) }

    /// The mood closest to a place on the scale, which may lie between two moods or past the ends.
    static func nearest(to position: CGFloat) -> Mood {
        allCases[min(max(Int(position.rounded()), 0), allCases.count - 1)]
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double(hex >> 16 & 0xFF) / 255,
                  green: Double(hex >> 8 & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}
