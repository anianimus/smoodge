import XCTest
#if canImport(UIKit)
import UIKit
#endif
@testable import MyMoods

final class MoodTests: XCTestCase {
    func testAllElevenMoodsInOrder() {
        let expected: [(String, UInt32)] = [
            ("Absolute disaster", 0xE5392B), ("Everything went wrong", 0xF2572B), ("Barely got through", 0xF97F35),
            ("Heavy day", 0xF9A01B), ("Lost in my thoughts", 0xF7C531), ("Just a normal day", 0x93C947),
            ("Calm and steady", 0x3DAA63), ("Productive day", 0x5BB8F5), ("Really good day", 0x4A82F0),
            ("Wonderful day", 0xA77BE0), ("Best day of my life", 0xF283BC),
        ]
        XCTAssertEqual(Mood.allCases.map(\.rawValue), Array(0...10))
        XCTAssertEqual(Mood.allCases.map(\.phrase), expected.map(\.0))
        XCTAssertEqual(Mood.allCases.map(\.hex), expected.map(\.1))
        XCTAssertEqual(Mood.productiveDay.spokenLabel, "Productive day, 7 out of 10")
    }

    func testEveryMoodHasItsOwnSilhouette() {
        let outlines = Mood.allCases.map { mood in
            CharacterArt.of(mood).body.map { $0.path.description }.joined()
        }
        XCTAssertEqual(Set(outlines).count, 11)
        XCTAssertFalse(outlines.contains(""))
    }

    #if canImport(UIKit)
    func testBundledFontIsRegistered() {
        for weight in TypeStyle.Weight.allCases {
            XCTAssertNotNil(UIFont(name: weight.rawValue, size: 17), weight.rawValue)
        }
    }
    #endif
}
