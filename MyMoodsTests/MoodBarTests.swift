import XCTest
@testable import MyMoods

final class MoodBarTests: XCTestCase {
    private let bar = MoodBar(width: 353)

    func testTheBarIsAlwaysFull() {
        for position in [-0.25, 0, 2.5, 5, 7.9, 10, 10.25] as [CGFloat] {
            let colors = Mood.allCases.map { bar.width(of: $0, at: position) }.reduce(0, +)
            XCTAssertEqual(colors + 10 * MoodBar.gap, 353, accuracy: 0.001, "At \(position)")
        }
        XCTAssertEqual(bar.width(of: .normalDay, at: 5), MoodBar.wide)
        XCTAssertEqual(bar.width(of: .heavyDay, at: 5), 24.5)
    }

    func testAFingerFindsTheColorUnderIt() {
        for shown in Mood.allCases {
            var x: CGFloat = 0
            for mood in Mood.allCases {
                let width = bar.width(of: mood, at: CGFloat(shown.rawValue))
                for part in [0.05, 0.5, 0.95] {
                    XCTAssertEqual(bar.mood(at: x + part * width, shown: shown), mood, "\(mood) while \(shown) is wide")
                }
                x += width + MoodBar.gap
            }
        }
    }

    func testAFingerPastTheEndsStaysOnTheLastColor() {
        XCTAssertEqual(bar.mood(at: -80, shown: .normalDay), .absoluteDisaster)
        XCTAssertEqual(bar.mood(at: 500, shown: .normalDay), .bestDayOfMyLife)
        XCTAssertEqual(bar.mood(at: 500, shown: .bestDayOfMyLife), .bestDayOfMyLife)
    }

    func testTheNearestMood() {
        XCTAssertEqual(Mood.nearest(to: 5.4), .normalDay)
        XCTAssertEqual(Mood.nearest(to: 5.6), .calmAndSteady)
        XCTAssertEqual(Mood.nearest(to: -3), .absoluteDisaster)
        XCTAssertEqual(Mood.nearest(to: 14), .bestDayOfMyLife)
    }
}
